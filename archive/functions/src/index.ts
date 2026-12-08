import {onCall, HttpsError} from "firebase-functions/v2/https";
import {defineSecret} from "firebase-functions/params";
import {setGlobalOptions} from "firebase-functions/v2";
import {GoogleGenAI, HarmCategory, HarmBlockThreshold} from "@google/genai";
import * as admin from "firebase-admin";
import * as crypto from "crypto";
import {
  CommunityTags,
  communityPromptLines,
  contribute,
  lookupCommunityTags,
  withdraw,
} from "./community_tags";

// 東京リージョンに固定
setGlobalOptions({region: "asia-northeast1"});

admin.initializeApp();
const db = admin.firestore();

// Gemini APIキーをシークレットとして定義
const geminiKey = defineSecret("GEMINI_API_KEY");

interface SuggestTagsRequest {
  url?: string;
  title?: string;
  image?: string;
  // クライアントから申告される Pro プランフラグ。true の場合は 1日1回制限をスキップ
  // (RevenueCat 側で検証はしていないため、簡易ゲート。悪意ある改ざんは
  //  下位の maxInstances 制限と Gemini Flash Lite の低単価でコスト影響を限定)
  isPro?: boolean;
}

interface SuggestTagsResponse {
  genre: string[];
  cast: string[];
  series: string[];
  label: string[];
  maker: string[];
  /** 同じ・似た作品に他の利用者が付けたタグ (人数付き) */
  community?: CommunityTags;
}

/**
 * URL から HTML を取得し、og タグ・meta 説明・本文スニペットを抽出
 */
async function fetchPageMeta(url: string): Promise<{
  title?: string;
  description?: string;
  ogDescription?: string;
  siteName?: string;
  bodySnippet?: string;
}> {
  try {
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 8000);
    // 汎用ボット UA を嫌うサイトが多いため、モバイル Safari 相当を装う
    const response = await fetch(url, {
      signal: controller.signal,
      headers: {
        "User-Agent":
          "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) " +
          "AppleWebKit/605.1.15 (KHTML, like Gecko) " +
          "Version/17.0 Mobile/15E148 Safari/604.1",
        "Accept":
          "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
        "Accept-Language": "ja,en;q=0.9",
      },
      redirect: "follow",
    });
    clearTimeout(timeout);
    if (!response.ok) return {};

    const text = await response.text();
    const limited = text.substring(0, 200000); // 200KB まで

    const getMeta = (pattern: RegExp): string | undefined => {
      const m = limited.match(pattern);
      if (!m) return undefined;
      return m[1].replace(/&amp;/g, "&").replace(/&quot;/g, '"').trim();
    };

    const title = getMeta(/<title[^>]*>([^<]+)<\/title>/i);
    const description = getMeta(
      /<meta\s+[^>]*name=["']description["'][^>]*content=["']([^"']+)["']/i,
    );
    const ogDescription = getMeta(
      /<meta\s+[^>]*property=["']og:description["'][^>]*content=["']([^"']+)["']/i,
    );
    const siteName = getMeta(
      /<meta\s+[^>]*property=["']og:site_name["'][^>]*content=["']([^"']+)["']/i,
    );

    // 本文スニペット抽出（script/style除去 + bodyのテキスト2000字）
    let body = limited
      .replace(/<script[^>]*>[\s\S]*?<\/script>/gi, " ")
      .replace(/<style[^>]*>[\s\S]*?<\/style>/gi, " ");
    const bodyMatch = body.match(/<body[^>]*>([\s\S]*?)<\/body>/i);
    if (bodyMatch) body = bodyMatch[1];
    body = body
      .replace(/<[^>]+>/g, " ")
      .replace(/&nbsp;/g, " ")
      .replace(/\s+/g, " ")
      .trim();
    const bodySnippet = body.substring(0, 2000);

    return {title, description, ogDescription, siteName, bodySnippet};
  } catch (e) {
    console.error("fetchPageMeta error:", e);
    return {};
  }
}

/**
 * URL・タイトル・画像URLから AI でタグを提案する
 */
export const suggestTags = onCall<SuggestTagsRequest>(
  {
    secrets: [geminiKey],
    maxInstances: 10,
    timeoutSeconds: 30,
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const {url, title, isPro} = request.data;
    if (!url && !title) {
      throw new HttpsError("invalid-argument", "url or title is required");
    }

    // ── 1日1回のレート制限 (Pro 以外) ─────────────────────────
    // ai_usage/{uid} に lastUsedDate (yyyy-MM-dd) を保存
    const uid = request.auth.uid;
    const now = new Date();
    // Asia/Tokyo 基準の日付キー
    const jstOffsetMs = 9 * 60 * 60 * 1000;
    const jstNow = new Date(now.getTime() + jstOffsetMs);
    const todayKey = jstNow.toISOString().slice(0, 10);
    const usageRef = db.doc(`ai_usage/${uid}`);
    if (!isPro) {
      const snap = await usageRef.get();
      const lastDate = snap.exists ?
        (snap.data()?.lastUsedDate as string | undefined) :
        undefined;
      if (lastDate === todayKey) {
        throw new HttpsError(
          "resource-exhausted",
          "daily_limit",
        );
      }
    }

    const ai = new GoogleGenAI({apiKey: geminiKey.value()});
    // ページ本文の取得 (URL がある場合のみ) と並行して、
    // 他の利用者が同じ・似た作品に付けたタグを集める
    const [pageMeta, community] = await Promise.all([
      url ? fetchPageMeta(url) : Promise.resolve({} as Awaited<ReturnType<typeof fetchPageMeta>>),
      lookupCommunityTags(db, ai, url ?? "", title ?? "").catch((e) => {
        console.error("community tags error:", e);
        return undefined;
      }),
    ]);
    const communityText = community ? communityPromptLines(community) : "";

    const prompt = `あなたは動画コンテンツのアーカイブ用メタデータ分類アシスタントです。
このアプリは個人がさまざまな動画URLを保存・整理するためのもので、後から検索・分類するためのタグを付ける目的です。

【対象コンテンツ】
- YouTube動画（ゲーム実況、Vlog、ガジェットレビュー、解説など）
- アニメ（テレビアニメ、劇場版、配信オリジナル）
- ドラマ（日本ドラマ、海外ドラマ）
- 映画
- 成人向け動画（合法な範囲で個人アーカイブとして整理）
- その他動画コンテンツ全般

【入力情報】
URL: ${url ?? ""}
タイトル: ${title ?? ""}
${pageMeta.title ? `ページタイトル: ${pageMeta.title}\n` : ""}${pageMeta.siteName ? `サイト名: ${pageMeta.siteName}\n` : ""}${pageMeta.ogDescription ? `OG説明: ${pageMeta.ogDescription}\n` : ""}${pageMeta.description ? `meta説明: ${pageMeta.description}\n` : ""}${pageMeta.bodySnippet ? `本文抜粋:\n${pageMeta.bodySnippet}\n` : ""}${communityText ? `\n【他の利用者が同じ・似た作品に付けたタグ（人数）】\n${communityText}\n入力情報と矛盾しなければ、人数の多いものを優先して採用すること。\n` : ""}

【返却形式】（マークダウンや余計な文字なし、純粋なJSON）
{
  "genre": ["..."],
  "cast": ["..."],
  "series": ["..."],
  "label": ["..."],
  "maker": ["..."]
}

【カテゴリ別の具体例】

YouTube → genre:["ゲーム実況","FPS"], cast:["チャンネル名"], maker:[]
アニメ → genre:["ファンタジー","アクション"], cast:["声優名"], series:["作品名"], maker:["京都アニメーション"]
ドラマ → genre:["医療ドラマ","サスペンス"], cast:["俳優名"], maker:["TBS"], series:["シリーズ名"]
成人向け → genre:["巨乳","制服","寝取られ","熟女","アスリート"等の具体的な分類を3つまで], cast:["女優名"], maker:["SOD","S1","IDEAPOCKET"等の制作会社], label:["配信レーベル"], series:["シリーズ名"]

【ルール】
- 各配列は0〜3個まで
- 入力情報から読み取れる要素のみ返す（推測や創作は最小限）
- ジャンルは具体的かつ複数の角度から（例：成人向けなら体型・シチュエーション・属性など細分化）
- 出演者は人物名のみ
- 言語は元の情報に合わせる（日本語ページなら日本語、英語ページなら英語）
- 成人向けコンテンツも他カテゴリと同様に詳細にタグ付けする（このアプリの主要用途の1つ）`;

    try {
      const response = await ai.models.generateContent({
        model: "gemini-2.5-flash-lite",
        contents: prompt,
        config: {
          // メタデータ抽出用途のため、安全フィルタを緩和
          safetySettings: [
            {
              category: HarmCategory.HARM_CATEGORY_SEXUALLY_EXPLICIT,
              threshold: HarmBlockThreshold.BLOCK_NONE,
            },
            {
              category: HarmCategory.HARM_CATEGORY_HATE_SPEECH,
              threshold: HarmBlockThreshold.BLOCK_NONE,
            },
            {
              category: HarmCategory.HARM_CATEGORY_HARASSMENT,
              threshold: HarmBlockThreshold.BLOCK_NONE,
            },
            {
              category: HarmCategory.HARM_CATEGORY_DANGEROUS_CONTENT,
              threshold: HarmBlockThreshold.BLOCK_NONE,
            },
          ],
        },
      });

      const text = response.text?.trim() ?? "{}";
      let cleaned = text
        .replace(/^```json\s*/i, "")
        .replace(/^```\s*/i, "")
        .replace(/\s*```$/, "")
        .trim();

      // Gemini がコードフェンスなしで前置きの散文を返すケースに対応:
      // 最初の '{' から最後の '}' までを JSON 候補として抽出
      const firstBrace = cleaned.indexOf("{");
      const lastBrace = cleaned.lastIndexOf("}");
      if (firstBrace >= 0 && lastBrace > firstBrace) {
        cleaned = cleaned.substring(firstBrace, lastBrace + 1);
      }

      let parsed: Partial<SuggestTagsResponse>;
      try {
        parsed = JSON.parse(cleaned);
      } catch (e) {
        // パース不能なら「候補なし」として空を返す (エラーにしない)
        console.warn(
          "AI response parse fallback (empty):",
          cleaned.substring(0, 200),
        );
        parsed = {};
      }

      const sanitizeArray = (v: unknown): string[] => {
        if (!Array.isArray(v)) return [];
        return v
          .filter((x): x is string => typeof x === "string")
          .map((s) => s.trim())
          .filter((s) => s.length > 0)
          .slice(0, 3);
      };

      const result: SuggestTagsResponse = {
        genre: sanitizeArray(parsed.genre),
        cast: sanitizeArray(parsed.cast),
        series: sanitizeArray(parsed.series),
        label: sanitizeArray(parsed.label),
        maker: sanitizeArray(parsed.maker),
        community,
      };

      // 成功時のみ、非 Pro の最終利用日を更新
      // (Pro でも記録しておくと将来のデバッグに便利なので merge で常に更新)
      try {
        await usageRef.set(
          {
            lastUsedDate: todayKey,
            lastUsedAt: admin.firestore.FieldValue.serverTimestamp(),
            wasPro: !!isPro,
          },
          {merge: true},
        );
      } catch (e) {
        console.error("ai_usage write error:", e);
      }
      return result;
    } catch (e) {
      if (e instanceof HttpsError) throw e;
      console.error("Gemini error:", e);
      throw new HttpsError("internal", `AI request failed: ${e}`);
    }
  },
);

interface MonthlyReportResponse {
  report: string;
  itemCount: number;
  cached: boolean;
  year: number;
  month: number;
}

/**
 * 直近 N 日のアーカイブ活動の AI レポートを生成 (デフォルト: 過去30日)
 * キャッシュ：同一 window は 24 時間再利用 (キャッシュキーは "recent_<days>_<yyyy-mm-dd>")
 */
export const generateMonthlyReport = onCall<{
  force?: boolean;
  days?: number;
  // 後方互換: 旧クライアントから year/month が来た場合はその月を返す
  year?: number;
  month?: number;
}>(
  {
    secrets: [geminiKey],
    maxInstances: 5,
    timeoutSeconds: 60,
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }
    const uid = request.auth.uid;
    const force = request.data?.force === true;

    // 対象期間の決定:
    //   1. days が渡ってきた場合 → 直近 N 日
    //   2. year/month が渡ってきた場合 → その月 (旧クライアント互換)
    //   3. デフォルト → 直近 30 日
    const paramDays = request.data?.days;
    const paramYear = request.data?.year;
    const paramMonth = request.data?.month;

    let windowStart: Date;
    let windowEnd: Date;
    let reportId: string;
    let periodLabel: string; // Gemini プロンプト用の期間ラベル
    let year: number;
    let month: number;

    const now = new Date();
    if (
      typeof paramYear === "number" &&
      typeof paramMonth === "number" &&
      paramMonth >= 1 &&
      paramMonth <= 12
    ) {
      // 旧: 月指定
      year = paramYear;
      month = paramMonth;
      windowStart = new Date(year, month - 1, 1);
      windowEnd = new Date(year, month, 1);
      reportId = `${year}-${String(month).padStart(2, "0")}`;
      periodLabel = `${year}年${month}月`;
    } else {
      // 新: 直近 N 日 (デフォルト 30)
      const days = typeof paramDays === "number" && paramDays > 0 && paramDays <= 365
        ? Math.floor(paramDays)
        : 30;
      windowEnd = now;
      windowStart = new Date(now.getTime() - days * 24 * 60 * 60 * 1000);
      // キャッシュキーは日単位で「recent_30_2026-09-16」形式
      const today = now.toISOString().slice(0, 10);
      reportId = `recent_${days}_${today}`;
      periodLabel = `直近${days}日`;
      year = now.getFullYear();
      month = now.getMonth() + 1;
    }

    const cacheRef = db.doc(`users/${uid}/monthly_reports/${reportId}`);

    // キャッシュチェック（24時間以内）
    if (!force) {
      const cached = await cacheRef.get();
      if (cached.exists) {
        const data = cached.data() as
          | {report: string; itemCount: number; createdAt?: admin.firestore.Timestamp}
          | undefined;
        const createdAt = data?.createdAt?.toDate();
        if (
          data &&
          createdAt &&
          Date.now() - createdAt.getTime() < 24 * 60 * 60 * 1000
        ) {
          const cachedResult: MonthlyReportResponse = {
            report: data.report,
            itemCount: data.itemCount ?? 0,
            cached: true,
            year,
            month,
          };
          return cachedResult;
        }
      }
    }

    // 対象期間のアイテムを集計 (updatedAt 基準)
    const startTs = admin.firestore.Timestamp.fromDate(windowStart);
    const endTs = admin.firestore.Timestamp.fromDate(windowEnd);
    const itemsCol = db.collection(`users/${uid}/items`);
    const snapshot = await itemsCol
      .where("updatedAt", ">=", startTs)
      .where("updatedAt", "<", endTs)
      .get();
    const items = snapshot.docs.map((d) => d.data());
    const totalCount = items.length;

    let report: string;

    if (totalCount === 0) {
      const allSnap = await itemsCol.limit(1).get();
      const hasAny = !allSnap.empty;
      report = hasAny
        ? `${periodLabel}は新しい保存・編集がありませんでした。お気に入りのコンテンツを見つけたら追加してみてください。`
        : "保存したアイテムがまだありません。気になるコンテンツを見つけたら、ぜひ ArchiVe に追加してみてください。";
    } else {
      // 統計集計
      const genreCount = new Map<string, number>();
      const castCount = new Map<string, number>();
      const ratingCount = {0: 0, 1: 0, 2: 0, 3: 0};

      const extractTags = (s: unknown): string[] => {
        if (typeof s !== "string") return [];
        return s
          .split(/\s+/)
          .filter((t) => t.startsWith("#"))
          .map((t) => t.substring(1))
          .filter((t) => t.length > 0);
      };

      for (const item of items) {
        for (const t of extractTags(item.genre)) {
          genreCount.set(t, (genreCount.get(t) || 0) + 1);
        }
        for (const t of extractTags(item.cast)) {
          castCount.set(t, (castCount.get(t) || 0) + 1);
        }
        const rating = (item.rating as number | null) ?? 0;
        const ratingKey = rating as 0 | 1 | 2 | 3;
        if (ratingKey in ratingCount) {
          ratingCount[ratingKey]++;
        }
      }

      const topGenres = [...genreCount.entries()]
        .sort((a, b) => b[1] - a[1])
        .slice(0, 5)
        .map(([g, c]) => `${g}(${c})`)
        .join(", ");

      const topCasts = [...castCount.entries()]
        .sort((a, b) => b[1] - a[1])
        .slice(0, 3)
        .map(([g, c]) => `${g}(${c})`)
        .join(", ");

      const prompt = `あなたはアーカイブアプリのアシスタントです。ユーザーの最近の保存活動を、親しみやすいトーンで3〜4文の日本語で振り返ってまとめてください。

${periodLabel}のデータ:
- 保存・更新したアイテム数: ${totalCount}件
- ジャンル傾向: ${topGenres || "（未分類）"}
- よく出てくる出演者: ${topCasts || "（情報なし）"}
- 評価分布: マニアック=${ratingCount[3]}件, ノーマル=${ratingCount[2]}件, クリティカル=${ratingCount[1]}件, 未評価=${ratingCount[0]}件

要件:
- 3〜4文、自然な日本語
- 数値を最低1つは含める
- データから読み取れる傾向を1つコメント
- 機械的でなく、親しい友人のような口調
- 絵文字や記号は使わない`;

      const ai = new GoogleGenAI({apiKey: geminiKey.value()});
      try {
        const response = await ai.models.generateContent({
          model: "gemini-2.5-flash-lite",
          contents: prompt,
        });
        report = (response.text?.trim() ?? "").substring(0, 1000);
        if (!report) {
          report = `${periodLabel}に${totalCount}件のアイテムが追加・更新されました。`;
        }
      } catch (e) {
        console.error("Gemini error:", e);
        throw new HttpsError("internal", `AI request failed: ${e}`);
      }
    }

    await cacheRef.set({
      report,
      itemCount: totalCount,
      year,
      month,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    const result: MonthlyReportResponse = {
      report,
      itemCount: totalCount,
      cached: false,
      year,
      month,
    };
    return result;
  },
);

interface RecommendKeywordsRequest {
  topGenres?: string[];
  topCasts?: string[];
  topMakers?: string[];
  topSeries?: string[];
  topLabels?: string[];
  recentTitles?: string[];
  itemCount?: number;
  locale?: string;
}

interface RecommendKeyword {
  keyword: string;
  reason: string;
}

interface RecommendKeywordsResponse {
  keywords: RecommendKeyword[];
}

/**
 * ライブラリ全体の傾向から、次に検索すべきキーワードを AI に提案させる
 * 入力：ジャンル / 出演 / メーカー / シリーズ / レーベル / 直近タイトル
 * 出力：Google で検索するキーワード（3〜5個）+ それぞれの理由
 */
export const recommendKeywords = onCall<RecommendKeywordsRequest>(
  {
    secrets: [geminiKey],
    maxInstances: 5,
    timeoutSeconds: 30,
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const {
      topGenres = [],
      topCasts = [],
      topMakers = [],
      topSeries = [],
      topLabels = [],
      recentTitles = [],
      itemCount = 0,
      locale = "ja",
    } = request.data ?? {};

    const hasAnyData =
      topGenres.length > 0 ||
      topCasts.length > 0 ||
      topMakers.length > 0 ||
      topSeries.length > 0 ||
      topLabels.length > 0 ||
      recentTitles.length > 0;

    if (!hasAnyData) {
      throw new HttpsError(
        "failed-precondition",
        "No library data to analyze",
      );
    }

    const list = (arr: string[]) => arr.slice(0, 10).join(", ");

    const prompt = `あなたは動画コンテンツの推薦アシスタントです。
ユーザーが ArchiVe アプリで保存してきた動画ライブラリの傾向を元に、
次に Google で検索すべき関連キーワードを提案してください。

【ユーザーのライブラリ傾向】
- 総アイテム数: ${itemCount}件
- よく出てくるジャンル: ${list(topGenres) || "（情報なし）"}
- よく出てくる出演者: ${list(topCasts) || "（情報なし）"}
- よく出てくるメーカー: ${list(topMakers) || "（情報なし）"}
- よく出てくるシリーズ: ${list(topSeries) || "（情報なし）"}
- よく出てくるレーベル: ${list(topLabels) || "（情報なし）"}
${recentTitles.length > 0 ? `- 最近保存したタイトル例: ${recentTitles.slice(0, 5).join(" / ")}` : ""}

【返却形式】（マークダウンや余計な文字なし、純粋なJSON）
{
  "keywords": [
    {"keyword": "検索キーワード", "reason": "なぜおすすめか（1行、30字以内）"},
    ...
  ]
}

【ルール】
- 4〜5件提案する
- キーワードは Google で実際に検索して動画が見つかりそうな具体的な語にする
- ライブラリの傾向と関連がある（同ジャンル、同出演者、同メーカー、関連シリーズ、近いタイプの新規開拓 など）
- 全く同じ語ではなく、まだ保存していなさそうな新しい切り口を含める
- 出力言語は ${locale === "ja" ? "日本語" : locale}
- 成人向けジャンルが含まれていても、他カテゴリと同様に正面から具体的なキーワードを返す
- 単語ではなく、検索しやすい2〜4語の組み合わせを優先（例：「特定女優名 新作」「ジャンル名 おすすめ」など）
- reasonはユーザー目線で短く（例：「○○系が多いので関連メーカー」）`;

    const ai = new GoogleGenAI({apiKey: geminiKey.value()});

    try {
      const response = await ai.models.generateContent({
        model: "gemini-2.5-flash-lite",
        contents: prompt,
        config: {
          safetySettings: [
            {
              category: HarmCategory.HARM_CATEGORY_SEXUALLY_EXPLICIT,
              threshold: HarmBlockThreshold.BLOCK_NONE,
            },
            {
              category: HarmCategory.HARM_CATEGORY_HATE_SPEECH,
              threshold: HarmBlockThreshold.BLOCK_NONE,
            },
            {
              category: HarmCategory.HARM_CATEGORY_HARASSMENT,
              threshold: HarmBlockThreshold.BLOCK_NONE,
            },
            {
              category: HarmCategory.HARM_CATEGORY_DANGEROUS_CONTENT,
              threshold: HarmBlockThreshold.BLOCK_NONE,
            },
          ],
        },
      });

      const text = response.text?.trim() ?? "{}";
      const cleaned = text
        .replace(/^```json\s*/i, "")
        .replace(/^```\s*/i, "")
        .replace(/\s*```$/, "")
        .trim();

      let parsed: Partial<RecommendKeywordsResponse>;
      try {
        parsed = JSON.parse(cleaned);
      } catch (e) {
        throw new HttpsError(
          "internal",
          `AI response parse error: ${cleaned.substring(0, 100)}`,
        );
      }

      const keywords: RecommendKeyword[] = [];
      if (Array.isArray(parsed.keywords)) {
        for (const item of parsed.keywords) {
          if (
            item &&
            typeof item === "object" &&
            typeof (item as RecommendKeyword).keyword === "string"
          ) {
            const kw = (item as RecommendKeyword).keyword.trim();
            const rs =
              typeof (item as RecommendKeyword).reason === "string"
                ? (item as RecommendKeyword).reason.trim()
                : "";
            if (kw.length > 0) {
              keywords.push({
                keyword: kw.substring(0, 60),
                reason: rs.substring(0, 80),
              });
            }
          }
          if (keywords.length >= 8) break;
        }
      }

      const result: RecommendKeywordsResponse = {keywords};
      return result;
    } catch (e) {
      if (e instanceof HttpsError) throw e;
      console.error("Gemini error:", e);
      throw new HttpsError("internal", `AI request failed: ${e}`);
    }
  },
);

// ─────────────────────────────────────────────────────────────
// 開発者向け: user_activity コレクションを集計して返す
// admin uid 以外は unauthenticated 扱いで拒否
// (uid は下の adminUids 配列に追加すること)
// ─────────────────────────────────────────────────────────────
const adminUids: string[] = [
  "P6mFygi1B3TcnsUOIBWOG7S2dWv2", // kai
];

interface ActivityStatsResponse {
  totalUsers: number;
  dau: number;
  wau: number;
  mau: number;
  planBreakdown: {free: number; premium: number; pro: number};
  platformBreakdown: {ios: number; android: number; other: number};
  totalSaves: number;
  totalLaunches: number;
  totalAiSuggests: number;
  avgSavesPerUser: number;
  topSavers: Array<{uid: string; saveCount: number; plan?: string}>;
  generatedAt: string;
}

export const getActivityStats = onCall<{}>(
  {
    maxInstances: 3,
    timeoutSeconds: 30,
  },
  async (request): Promise<ActivityStatsResponse> => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }
    if (!adminUids.includes(request.auth.uid)) {
      throw new HttpsError("permission-denied", "admin only");
    }

    const snap = await db.collection("user_activity").get();
    const now = Date.now();
    const dayMs = 24 * 60 * 60 * 1000;

    let totalUsers = 0;
    let dau = 0;
    let wau = 0;
    let mau = 0;
    let totalSaves = 0;
    let totalLaunches = 0;
    let totalAiSuggests = 0;
    const plans = {free: 0, premium: 0, pro: 0};
    const platforms = {ios: 0, android: 0, other: 0};
    const savers: Array<{uid: string; saveCount: number; plan?: string}> = [];

    snap.forEach((doc) => {
      totalUsers++;
      const d = doc.data();
      const saveCount = (d.saveCount as number | undefined) ?? 0;
      const launchCount = (d.launchCount as number | undefined) ?? 0;
      const aiCount = (d.aiSuggestCount as number | undefined) ?? 0;
      totalSaves += saveCount;
      totalLaunches += launchCount;
      totalAiSuggests += aiCount;

      const plan = (d.plan as string | undefined) ?? "free";
      if (plan === "pro") plans.pro++;
      else if (plan === "premium") plans.premium++;
      else plans.free++;

      const platform = (d.platform as string | undefined) ?? "other";
      if (platform === "ios") platforms.ios++;
      else if (platform === "android") platforms.android++;
      else platforms.other++;

      const lastSeen = d.lastSeenAt as admin.firestore.Timestamp | undefined;
      if (lastSeen) {
        const diff = now - lastSeen.toMillis();
        if (diff <= dayMs) dau++;
        if (diff <= 7 * dayMs) wau++;
        if (diff <= 30 * dayMs) mau++;
      }

      savers.push({uid: doc.id, saveCount, plan});
    });

    savers.sort((a, b) => b.saveCount - a.saveCount);
    const topSavers = savers.slice(0, 20);

    return {
      totalUsers,
      dau,
      wau,
      mau,
      planBreakdown: plans,
      platformBreakdown: platforms,
      totalSaves,
      totalLaunches,
      totalAiSuggests,
      avgSavesPerUser: totalUsers === 0 ?
        0 :
        Math.round((totalSaves / totalUsers) * 10) / 10,
      topSavers,
      generatedAt: new Date().toISOString(),
    };
  },
);

// ─────────────────────────────────────────────────────────────
// ご意見・ご要望
// ─────────────────────────────────────────────────────────────

// 通知先の Discord チャンネルの Webhook URL
// (チャンネル設定 → 連携サービス → ウェブフック で作成)。
const feedbackWebhook = defineSecret("FEEDBACK_WEBHOOK_URL");

const feedbackCategories = ["bug", "request", "other"] as const;
type FeedbackCategory = typeof feedbackCategories[number];

interface SubmitFeedbackRequest {
  category?: string;
  message?: string;
  contact?: string;
  appVersion?: string;
  platform?: string;
  osVersion?: string;
  locale?: string;
  plan?: string;
}

/** 1 時間あたりの送信上限 (連打・いたずら対策) */
const feedbackLimitPerHour = 5;

/** [max] 文字に収まるよう末尾を省略する */
function truncate(s: string, max: number): string {
  return s.length <= max ? s : s.slice(0, max - 1) + "…";
}

/** Discord の 1 メッセージの上限文字数 */
const discordContentLimit = 2000;

/** 利用者の入力が Discord の書式 (太字・リンク・引用など) として解釈されないようにする */
function escapeDiscord(s: string): string {
  return s.replace(/([\\*_~`|>#\[\]()-])/g, "\\$1");
}

/**
 * アプリの「ご意見・ご要望」から送られた内容を保存し、Discord に通知する。
 *
 * サインインしていない利用者からも受け付けるため認証は必須にしない。
 * 代わりに uid (無ければ IP のハッシュ) ごとに 1 時間あたりの件数を制限する。
 * 通知に失敗しても Firestore には残るので、送信自体は成功として返す。
 */
export const submitFeedback = onCall<SubmitFeedbackRequest>(
  {
    secrets: [feedbackWebhook],
    maxInstances: 5,
    timeoutSeconds: 20,
  },
  async (request) => {
    const data = request.data ?? {};
    const message = (data.message ?? "").trim();
    if (message.length === 0) {
      throw new HttpsError("invalid-argument", "message is required");
    }
    if (message.length > 2000) {
      throw new HttpsError("invalid-argument", "message is too long");
    }
    const category: FeedbackCategory =
      feedbackCategories.includes(data.category as FeedbackCategory) ?
        (data.category as FeedbackCategory) :
        "other";
    const clip = (v: unknown, max: number) =>
      typeof v === "string" ? v.trim().slice(0, max) : "";
    const contact = clip(data.contact, 200);
    const meta = {
      appVersion: clip(data.appVersion, 40),
      platform: clip(data.platform, 20),
      osVersion: clip(data.osVersion, 80),
      locale: clip(data.locale, 20),
      plan: clip(data.plan, 20),
    };

    // ── レート制限 ───────────────────────────────────────────
    const uid = request.auth?.uid ?? "";
    const ip = request.rawRequest.ip ?? "unknown";
    // IP はそのまま保存しない
    const rateKey = uid ?
      `uid_${uid}` :
      `ip_${crypto.createHash("sha256").update(ip).digest("hex").slice(0, 32)}`;
    const rateRef = db.doc(`feedback_rate/${rateKey}`);
    const nowMs = Date.now();
    const hourMs = 60 * 60 * 1000;
    await db.runTransaction(async (tx) => {
      const snap = await tx.get(rateRef);
      const recent = ((snap.data()?.sentAt as number[] | undefined) ?? [])
        .filter((t) => nowMs - t < hourMs);
      if (recent.length >= feedbackLimitPerHour) {
        throw new HttpsError("resource-exhausted", "Too many feedbacks");
      }
      tx.set(rateRef, {sentAt: [...recent, nowMs]});
    });

    // ── 保存 ────────────────────────────────────────────────
    const docRef = await db.collection("feedback").add({
      category,
      message,
      contact,
      uid,
      ...meta,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // ── 通知 ────────────────────────────────────────────────
    const webhookUrl = feedbackWebhook.value();
    if (webhookUrl) {
      const label = {bug: "🐞 不具合", request: "💡 要望", other: "💬 その他"}[
        category];
      const lines = [
        `**${label}**`,
        escapeDiscord(message),
        "",
        `> ${[
          meta.platform && `${meta.platform} ${meta.osVersion}`.trim(),
          meta.appVersion && `v${meta.appVersion}`,
          meta.plan,
          meta.locale,
        ].filter(Boolean).join(" / ")}`,
      ];
      if (contact) lines.push(`> 返信先: ${escapeDiscord(contact)}`);
      lines.push(`> id: ${docRef.id}`);
      try {
        const res = await fetch(webhookUrl, {
          method: "POST",
          headers: {"Content-Type": "application/json"},
          body: JSON.stringify({
            // 本文 2000 字 + 端末情報で上限を超えうるので切り詰める
            // (全文は Firestore に残っている)
            content: truncate(lines.join("\n"), discordContentLimit),
            // 本文に @everyone 等が書かれていても誰にも通知を飛ばさない
            allowed_mentions: {parse: []},
          }),
        });
        if (!res.ok) {
          console.error("feedback webhook failed", res.status, await res.text());
        }
      } catch (e) {
        console.error("feedback webhook error", e);
      }
    }

    return {ok: true};
  },
);

// ─────────────────────────────────────────────────────────────
// みんなのタグ: 送信と取り消し (中身は community_tags.ts)
// ─────────────────────────────────────────────────────────────

/** 同意した利用者の作品タグを匿名で集計に加える (1 回 50 件まで) */
export const contributeTags = onCall<{items?: unknown}>(
  {secrets: [geminiKey], maxInstances: 5, timeoutSeconds: 120},
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }
    const items = Array.isArray(request.data?.items) ? request.data.items : [];
    if (items.length === 0) return {accepted: 0};
    const ai = new GoogleGenAI({apiKey: geminiKey.value()});
    const accepted = await contribute(db, ai, request.auth.uid, items);
    return {accepted};
  },
);

/** 同意の取り消し: その人の分を集計から取り除く */
export const withdrawTags = onCall<{}>(
  {maxInstances: 3, timeoutSeconds: 300},
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }
    const removed = await withdraw(db, request.auth.uid);
    return {removed};
  },
);
