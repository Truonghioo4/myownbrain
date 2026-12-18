#!/usr/bin/env bun
/**
 * notify-slack.ts — Gửi tóm tắt audit vào self-DM Slack của CHỦ BRAIN bằng user token của chính họ.
 *
 * MyOwnBrain: bản chuẩn gửi vào DM của chủ brain (US59J9CRM) bằng key ở ~/Desktop/sources/ceo-brain.
 * Ở đây token và user id lấy qua `get-keys` (skill `secrets`), không đọc thẳng private/keys.json.
 *
 * Usage: bun notify-slack.ts "<text>"
 * Or:    echo "<text>" | bun notify-slack.ts -
 */

function secret(key: string): string {
  const r = Bun.spawnSync(["get-keys", key]);
  const v = r.stdout.toString().trim();
  if (r.exitCode !== 0 || !v) throw new Error(`[BLOCKED] chưa cấu hình ${key} (get-keys exit ${r.exitCode})`);
  return v;
}

async function getToken(): Promise<string> {
  return secret("slack.personal_access_token");
}

async function openDm(token: string, userId: string): Promise<string> {
  const r = await fetch("https://slack.com/api/conversations.open", {
    method: "POST",
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
    body: JSON.stringify({ users: userId }),
  }).then(r => r.json() as any);
  if (!r.ok) throw new Error(`conversations.open failed: ${r.error}`);
  return r.channel.id;
}

async function postMessage(token: string, channel: string, text: string): Promise<void> {
  const r = await fetch("https://slack.com/api/chat.postMessage", {
    method: "POST",
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
    body: JSON.stringify({ channel, text, as_user: true }),
  }).then(r => r.json() as any);
  if (!r.ok) throw new Error(`chat.postMessage failed: ${r.error}`);
}

async function main() {
  let text = process.argv[2];
  if (text === "-") {
    text = await new Response(Bun.stdin.stream()).text();
  }
  if (!text) {
    console.error("Usage: bun notify-slack.ts <text|->");
    process.exit(2);
  }
  const token = await getToken();
  const channel = await openDm(token, secret("slack.user_id"));
  await postMessage(token, channel, text);
  console.log(JSON.stringify({ ok: true, channel, chars: text.length }));
}

main().catch(e => { console.error(e); process.exit(1); });
