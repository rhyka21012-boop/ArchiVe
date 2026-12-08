#!/usr/bin/env node
// App Store Connect の「このバージョンの最新情報」(What's New) を、
// release/version.json の各言語の文言から書き込む。
//
// 使い方:
//   node tools/asc_whats_new.mjs 2.3.2           # 確認のみ (何も書き込まない)
//   node tools/asc_whats_new.mjs 2.3.2 --apply   # 書き込む
//
// 前提:
//   - App Store Connect に対象バージョン (iOS) が作成済みで、審査提出前であること
//   - 書き込む言語がアプリのローカライズに追加済みであること (無い言語は飛ばして報告する)
//
// 認証情報は環境変数で上書きできる (ASC_KEY_ID / ASC_ISSUER_ID / ASC_KEY_PATH)。
// .p8 の中身は表示もリポジトリへの保存もしない。

import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const KEY_ID = process.env.ASC_KEY_ID ?? '5PHKU25743';
const ISSUER_ID =
  process.env.ASC_ISSUER_ID ?? '88510854-82e4-47c3-9195-f944b382c7a8';
const KEY_PATH =
  process.env.ASC_KEY_PATH ??
  '/Users/kai/Desktop/ArchiVe/APIキー/ASOツール用/AuthKey_5PHKU25743.p8';
const APP_ID = '6751015790';
const API = 'https://api.appstoreconnect.apple.com/v1';

/// version.json の言語キー → App Store Connect のロケール。
/// 同じ文言を複数のロケールに入れたいものは配列にする。
/// zh (繁体字) は簡体字の文言しか無いため、zh-Hant には入れない。
const LOCALE_MAP = {
  ja: ['ja'],
  en: ['en-US', 'en-GB', 'en-AU', 'en-CA'],
  de: ['de-DE'],
  es: ['es-ES', 'es-MX'],
  fr: ['fr-FR', 'fr-CA'],
  ko: ['ko'],
  pt: ['pt-BR', 'pt-PT'],
  'zh-Hans': ['zh-Hans'],
};

const WHATS_NEW_LIMIT = 4000;

function base64url(buf) {
  return Buffer.from(buf)
    .toString('base64')
    .replace(/=/g, '')
    .replace(/\+/g, '-')
    .replace(/\//g, '_');
}

/// App Store Connect API 用の JWT (ES256, 有効期限 20 分未満)
function makeToken() {
  const key = fs.readFileSync(KEY_PATH, 'utf8');
  const now = Math.floor(Date.now() / 1000);
  const header = { alg: 'ES256', kid: KEY_ID, typ: 'JWT' };
  const payload = {
    iss: ISSUER_ID,
    iat: now,
    exp: now + 15 * 60,
    aud: 'appstoreconnect-v1',
  };
  const input = `${base64url(JSON.stringify(header))}.${base64url(
    JSON.stringify(payload),
  )}`;
  const signature = crypto.sign('sha256', Buffer.from(input), {
    key,
    dsaEncoding: 'ieee-p1363',
  });
  return `${input}.${base64url(signature)}`;
}

async function api(token, method, url, body) {
  const res = await fetch(url.startsWith('http') ? url : `${API}${url}`, {
    method,
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  if (!res.ok) {
    throw new Error(`${method} ${url} → ${res.status}\n${text}`);
  }
  return text ? JSON.parse(text) : null;
}

/// アプリ内のお知らせ文から、ストア向けに箇条書き部分だけを取り出す。
/// お知らせ文は「冒頭の一文 / 箇条書き / 締めの一文」の 3 段落構成で、
/// 冒頭 (「公開しました」) と締め (「アップデートして」) はストアでは不要なため。
/// 行頭に [android] が付いた行 (Android だけの改修) は除き、[ios] の印は外す。
function storeText(message) {
  const lines = message
    .split('\n')
    .filter((l) => !l.startsWith('[android]'))
    .map((l) => (l.startsWith('[ios]') ? l.slice('[ios]'.length) : l));
  const parts = lines.join('\n').split(/\n\s*\n/);
  const body = parts.length >= 3 ? parts.slice(1, -1).join('\n\n') : message;
  return body.trim();
}

async function main() {
  const args = process.argv.slice(2);
  const version = args.find((a) => !a.startsWith('--'));
  const apply = args.includes('--apply');
  if (!version) {
    console.error('使い方: node tools/asc_whats_new.mjs <バージョン> [--apply]');
    process.exit(1);
  }

  const here = path.dirname(fileURLToPath(import.meta.url));
  const release = JSON.parse(
    fs.readFileSync(path.join(here, '..', 'release', 'version.json'), 'utf8'),
  );
  if (release.latest_version !== version) {
    console.error(
      `release/version.json の latest_version (${release.latest_version}) が ` +
        `指定バージョン (${version}) と一致しません。中身を確認してください。`,
    );
    process.exit(1);
  }

  // ロケール → 書き込む文言
  const wanted = new Map();
  for (const [key, locales] of Object.entries(LOCALE_MAP)) {
    const msg = release.messages?.[key];
    if (!msg) continue;
    const text = storeText(msg);
    if (text.length > WHATS_NEW_LIMIT) {
      console.error(`${key}: ${text.length} 文字で上限 ${WHATS_NEW_LIMIT} を超えています`);
      process.exit(1);
    }
    for (const loc of locales) wanted.set(loc, text);
  }

  const token = makeToken();
  const versions = await api(
    token,
    'GET',
    `/apps/${APP_ID}/appStoreVersions?filter[versionString]=${encodeURIComponent(
      version,
    )}&filter[platform]=IOS`,
  );
  const ver = versions.data?.[0];
  if (!ver) {
    console.error(
      `App Store Connect に iOS のバージョン ${version} が見つかりません。` +
        '先にバージョンを作成してください。',
    );
    process.exit(1);
  }
  console.log(
    `バージョン ${version} (状態: ${ver.attributes.appStoreState ?? ver.attributes.appVersionState})`,
  );

  const locs = await api(
    token,
    'GET',
    `/appStoreVersions/${ver.id}/appStoreVersionLocalizations?limit=200`,
  );
  const existing = new Map(locs.data.map((d) => [d.attributes.locale, d]));

  const updates = [];
  for (const [loc, d] of existing) {
    const text = wanted.get(loc);
    if (text == null) {
      console.log(`\n[${loc}] 文言なし (変更しない)`);
      continue;
    }
    const current = d.attributes.whatsNew ?? '';
    if (current.trim() === text) {
      console.log(`\n[${loc}] 変更なし`);
      continue;
    }
    console.log(`\n[${loc}] ${current ? '書き換え' : '新規入力'}\n${text}`);
    updates.push({ loc, id: d.id, text });
  }
  const missing = [...wanted.keys()].filter((l) => !existing.has(l));
  if (missing.length) {
    console.log(
      `\n※ アプリに未追加のため飛ばした言語: ${missing.join(', ')}`,
    );
  }

  if (!apply) {
    console.log(
      `\n確認のみです (${updates.length} 言語を書き込み予定)。` +
        '書き込むには --apply を付けて実行してください。',
    );
    return;
  }
  for (const u of updates) {
    await api(token, 'PATCH', `/appStoreVersionLocalizations/${u.id}`, {
      data: {
        type: 'appStoreVersionLocalizations',
        id: u.id,
        attributes: { whatsNew: u.text },
      },
    });
    console.log(`書き込み完了: ${u.loc}`);
  }
  console.log(`\n${updates.length} 言語に書き込みました。`);
}

main().catch((e) => {
  console.error(e.message ?? e);
  process.exit(1);
});
