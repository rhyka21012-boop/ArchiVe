// ─────────────────────────────────────────────────────────────
// みんなのタグ
//
// 同意した利用者が保存した作品のタグを匿名で集計し、
// 同じ URL・同じ作品コード・似たタイトルの作品に付けられたタグを提案する。
//
// プライバシー:
//  - 受け取るのは URL・タイトル・タグ (出演者/ジャンル/シリーズ/レーベル/メーカー) のみ。
//    メモ・評価・リスト名は受け取らない
//  - URL はそのまま保存せず、正規化してハッシュ化したものを作品キーにする
//  - 利用者の uid は保存せず、ソルト付きハッシュ (contributor) で重複集計を防ぐ
//  - 3 人以上が付けたタグだけを他の人に提案する (1 人の個人的なタグは出さない)
//  - 同意を取り消すと、その人の分の集計を取り除く (withdrawTags)
// ─────────────────────────────────────────────────────────────

import * as admin from "firebase-admin";
import * as crypto from "crypto";
import {GoogleGenAI} from "@google/genai";

export const TAG_KEYS = ["cast", "genre", "series", "label", "maker"] as const;
export type TagKey = typeof TAG_KEYS[number];
export type TagSet = Record<TagKey, string[]>;
export type CommunityTags = Record<TagKey, Array<{name: string; count: number}>>;

/** この人数以上が付けたタグだけを提案する */
export const COMMUNITY_MIN_USERS = 3;
/** 似たタイトルとみなすコサイン距離 (1 - 類似度) の上限 */
const SIMILAR_TITLE_MAX_DISTANCE = 0.2;
const EMBEDDING_MODEL = "gemini-embedding-001";
const EMBEDDING_DIM = 768;
/** 1 人が 1 日に送れる作品数 (いたずらで集計を歪められないように) */
export const DAILY_CONTRIBUTION_LIMIT = 1000;

const COLLECTION = "tag_works";

export function emptyTagSet(): TagSet {
  return {cast: [], genre: [], series: [], label: [], maker: []};
}

/** 利用者の入力を、長さ・件数を制限した重複なしのタグにする */
export function sanitizeTagSet(raw: unknown): TagSet {
  const out = emptyTagSet();
  if (!raw || typeof raw !== "object") return out;
  for (const k of TAG_KEYS) {
    const v = (raw as Record<string, unknown>)[k];
    const list = Array.isArray(v) ? v :
      typeof v === "string" ? v.split(/[,、，]/) : [];
    const seen = new Set<string>();
    for (const x of list) {
      if (typeof x !== "string") continue;
      const s = x.trim().replace(/^#/, "").slice(0, 60);
      if (!s || seen.has(s)) continue;
      seen.add(s);
      out[k].push(s);
      if (out[k].length >= 10) break;
    }
  }
  return out;
}

function hasAnyTag(t: TagSet): boolean {
  return TAG_KEYS.some((k) => t[k].length > 0);
}

const TRACKING_PARAMS = /^(utm_.*|fbclid|gclid|yclid|mc_.*|ref|ref_src|si|feature|igshid|spm)$/i;

/** 同じ作品の URL を同じ文字列にそろえる (ホストの www・追跡用パラメータ・末尾スラッシュ等) */
export function normalizeUrl(raw: string): string | null {
  try {
    const u = new URL(raw.trim());
    if (!/^https?:$/.test(u.protocol)) return null;
    const host = u.hostname.toLowerCase().replace(/^(www|m)\./, "");
    const params = [...u.searchParams.entries()]
      .filter(([k]) => !TRACKING_PARAMS.test(k))
      .sort(([a], [b]) => a.localeCompare(b));
    const query = params.length ?
      "?" + params.map(([k, v]) => `${k}=${v}`).join("&") : "";
    const path = u.pathname.replace(/\/+$/, "") || "/";
    return `${host}${path}${query}`;
  } catch {
    return null;
  }
}

function sha(s: string, len = 40): string {
  return crypto.createHash("sha256").update(s).digest("hex").slice(0, len);
}

/** タイトルや URL に含まれる作品コード (例: ABC-123, abc00123) を取り出す */
export function workCodes(...texts: string[]): string[] {
  const codes = new Set<string>();
  const re = /(?:^|[^a-z0-9])([a-z]{2,6})[-_ ]?0{0,3}(\d{2,5})(?=[^0-9]|$)/gi;
  for (const t of texts) {
    if (!t) continue;
    for (const m of t.matchAll(re)) {
      const prefix = m[1].toUpperCase();
      // http, www などの URL の一部を作品コードと誤認しない
      if (/^(HTTP|HTTPS|WWW|HTML|PHP|MP|ID|PAGE|VIDEO|WATCH)$/.test(prefix)) continue;
      codes.add(`${prefix}-${String(Number(m[2])).padStart(3, "0")}`);
    }
  }
  return [...codes].slice(0, 3);
}

export function contributorId(uid: string): string {
  return sha(`archive-community-tags:${uid}`, 32);
}

function workKeysFor(url: string, title: string): {urlKey: string | null; codeKeys: string[]} {
  const norm = url ? normalizeUrl(url) : null;
  return {
    urlKey: norm ? `u_${sha(norm)}` : null,
    codeKeys: workCodes(title, url).map((c) => `c_${c}`),
  };
}

type Counts = Record<TagKey, Record<string, number>>;

function emptyCounts(): Counts {
  return {cast: {}, genre: {}, series: {}, label: {}, maker: {}};
}

/** 1 作品キーについて、ある利用者のタグを差し替える (null で取り除く) */
async function applyContribution(
  db: admin.firestore.Firestore,
  workKey: string,
  contributor: string,
  tags: TagSet | null,
  extra: {title?: string; embedding?: number[]} = {},
): Promise<void> {
  const workRef = db.collection(COLLECTION).doc(workKey);
  const conRef = workRef.collection("contributors").doc(contributor);
  await db.runTransaction(async (tx) => {
    const [workSnap, conSnap] = await Promise.all([tx.get(workRef), tx.get(conRef)]);
    const work = workSnap.data() ?? {};
    const counts: Counts = {...emptyCounts(), ...(work.counts ?? {})};
    const old = conSnap.exists ? sanitizeTagSet(conSnap.data()?.tags) : null;
    if (old) {
      for (const k of TAG_KEYS) {
        for (const name of old[k]) {
          const n = (counts[k][name] ?? 0) - 1;
          if (n > 0) counts[k][name] = n; else delete counts[k][name];
        }
      }
    }
    if (tags) {
      for (const k of TAG_KEYS) {
        for (const name of tags[k]) counts[k][name] = (counts[k][name] ?? 0) + 1;
      }
    }
    let users = (work.users as number | undefined) ?? 0;
    if (!old && tags) users++;
    if (old && !tags) users = Math.max(0, users - 1);

    const doc: Record<string, unknown> = {
      counts,
      users,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };
    const title = extra.title ?? work.title;
    if (title) doc.title = title;
    if (extra.embedding) {
      doc.embedding = admin.firestore.FieldValue.vector(extra.embedding);
    } else if (work.embedding) {
      doc.embedding = work.embedding;
    }
    // counts の中のキーを消せるよう、merge せずに丸ごと書き直す
    tx.set(workRef, doc);
    if (tags) {
      tx.set(conRef, {
        contributor,
        tags,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    } else if (conSnap.exists) {
      tx.delete(conRef);
    }
  });
}

/** タイトルを数値ベクトルにする (似たタイトル検索用) */
async function embed(
  ai: GoogleGenAI,
  texts: string[],
  taskType: "RETRIEVAL_DOCUMENT" | "RETRIEVAL_QUERY",
): Promise<number[][]> {
  if (texts.length === 0) return [];
  const res = await ai.models.embedContent({
    model: EMBEDDING_MODEL,
    contents: texts,
    config: {taskType, outputDimensionality: EMBEDDING_DIM},
  });
  return (res.embeddings ?? []).map((e) => e.values ?? []);
}

export interface ContributionItem {
  url?: string;
  title?: string;
  tags?: unknown;
}

/**
 * 利用者のタグを集計に加える。
 * タグが空の作品は「その人の分を取り除く」扱いにする (タグを全部消した場合)。
 */
export async function contribute(
  db: admin.firestore.Firestore,
  ai: GoogleGenAI,
  uid: string,
  items: ContributionItem[],
): Promise<number> {
  const contributor = contributorId(uid);

  // 1 日の上限
  const today = new Date(Date.now() + 9 * 3600 * 1000).toISOString().slice(0, 10);
  const quotaRef = db.doc(`tag_contrib_quota/${contributor}`);
  const quota = (await quotaRef.get()).data();
  const used = quota?.date === today ? (quota.count as number) : 0;
  const allowed = Math.max(0, DAILY_CONTRIBUTION_LIMIT - used);
  const batch = items.slice(0, Math.min(50, allowed));
  if (batch.length === 0) return 0;

  const prepared = batch.map((it) => {
    const url = (it.url ?? "").toString().slice(0, 2000);
    const title = (it.title ?? "").toString().trim().slice(0, 200);
    const tags = sanitizeTagSet(it.tags);
    return {url, title, tags, ...workKeysFor(url, title)};
  });

  // 似たタイトル検索用のベクトルは、URL の作品キーにだけ持たせる。
  // タイトルが変わっていない作品は計算し直さない
  const urlDocs = await Promise.all(prepared.map((p) =>
    p.urlKey ? db.collection(COLLECTION).doc(p.urlKey).get() : Promise.resolve(null)));
  const needEmbed = prepared
    .map((p, i) => ({p, i}))
    .filter(({p, i}) => p.urlKey && p.title && hasAnyTag(p.tags) &&
      (!urlDocs[i]?.data()?.embedding || urlDocs[i]?.data()?.title !== p.title));
  let vectors: number[][] = [];
  try {
    vectors = await embed(ai, needEmbed.map(({p}) => p.title), "RETRIEVAL_DOCUMENT");
  } catch (e) {
    console.error("embedding error:", e);
  }
  const vectorOf = new Map<number, number[]>();
  needEmbed.forEach(({i}, j) => {
    if (vectors[j]?.length) vectorOf.set(i, vectors[j]);
  });

  let done = 0;
  for (const [i, p] of prepared.entries()) {
    const tags = hasAnyTag(p.tags) ? p.tags : null;
    try {
      if (p.urlKey) {
        await applyContribution(db, p.urlKey, contributor, tags, {
          title: p.title || undefined,
          embedding: vectorOf.get(i),
        });
      }
      for (const key of p.codeKeys) {
        await applyContribution(db, key, contributor, tags, {title: p.title || undefined});
      }
      done++;
    } catch (e) {
      console.error("contribute error:", e);
    }
  }
  await quotaRef.set({date: today, count: used + done});
  return done;
}

/** 同意の取り消し: その人が送ったタグを集計から取り除く */
export async function withdraw(db: admin.firestore.Firestore, uid: string): Promise<number> {
  const contributor = contributorId(uid);
  let removed = 0;
  for (;;) {
    const snap = await db.collectionGroup("contributors")
      .where("contributor", "==", contributor)
      .limit(100)
      .get();
    if (snap.empty) break;
    for (const d of snap.docs) {
      const workKey = d.ref.parent.parent?.id;
      if (!workKey) {
        await d.ref.delete();
        continue;
      }
      await applyContribution(db, workKey, contributor, null);
      removed++;
    }
  }
  return removed;
}

function addCounts(
  acc: Record<TagKey, Map<string, number>>,
  counts: Counts | undefined,
  weight: number,
): void {
  if (!counts) return;
  for (const k of TAG_KEYS) {
    for (const [name, n] of Object.entries(counts[k] ?? {})) {
      if (n < COMMUNITY_MIN_USERS) continue;
      acc[k].set(name, Math.max(acc[k].get(name) ?? 0, Math.round(n * weight)));
    }
  }
}

/**
 * 同じ URL・同じ作品コード・似たタイトルの作品に、他の利用者が付けたタグを集める。
 * 似たタイトルの作品は同じ作品とは限らないため、人数を半分に割り引いて扱う。
 */
export async function lookupCommunityTags(
  db: admin.firestore.Firestore,
  ai: GoogleGenAI,
  url: string,
  title: string,
): Promise<CommunityTags> {
  const {urlKey, codeKeys} = workKeysFor(url, title);
  const acc: Record<TagKey, Map<string, number>> = {
    cast: new Map(), genre: new Map(), series: new Map(), label: new Map(), maker: new Map(),
  };

  const refs = [urlKey, ...codeKeys]
    .filter((k): k is string => !!k)
    .map((k) => db.collection(COLLECTION).doc(k));
  if (refs.length) {
    const snaps = await db.getAll(...refs);
    for (const s of snaps) addCounts(acc, s.data()?.counts, 1);
  }

  if (title) {
    try {
      const [vec] = await embed(ai, [title], "RETRIEVAL_QUERY");
      if (vec?.length) {
        const near = await db.collection(COLLECTION)
          .findNearest({
            vectorField: "embedding",
            queryVector: vec,
            limit: 6,
            distanceMeasure: "COSINE",
            distanceThreshold: SIMILAR_TITLE_MAX_DISTANCE,
          })
          .get();
        for (const d of near.docs) {
          if (d.id === urlKey) continue;
          addCounts(acc, d.data().counts, 0.5);
        }
      }
    } catch (e) {
      // ベクトル索引が未作成などでも、URL・作品コードの結果だけで続ける
      console.error("similar title search error:", e);
    }
  }

  const out = {} as CommunityTags;
  for (const k of TAG_KEYS) {
    out[k] = [...acc[k].entries()]
      // 3 人未満のタグは addCounts の時点で除いている (似たタイトルの割引後は 3 未満もありうる)
      .filter(([, n]) => n > 0)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 5)
      .map(([name, count]) => ({name, count}));
  }
  return out;
}

/** Gemini に参考として渡す文面 */
export function communityPromptLines(c: CommunityTags): string {
  const label: Record<TagKey, string> = {
    cast: "出演者", genre: "ジャンル", series: "シリーズ", label: "レーベル", maker: "メーカー",
  };
  const lines = TAG_KEYS
    .filter((k) => c[k].length)
    .map((k) => `${label[k]}: ${c[k].map((t) => `${t.name}(${t.count}人)`).join(", ")}`);
  return lines.join("\n");
}
