#!/usr/bin/env bun
/**
 * read-guard — PreToolUse guard chống Edit/Write/NotebookEdit một file CHƯA Read trong session.
 *
 * Friction #1 của harness-retro (top 3 tuần liền): agent sửa file "quen tay"
 * (MEMORY.md, SKILL.md, settings.json, file vừa tạo bằng Bash/heredoc) mà quên Read
 * → runtime trả "File has not been read yet" → mất 1-2 round-trip.
 *
 * Hai vai trong 1 file:
 *   - default (PreToolUse Edit|Write|NotebookEdit): nếu target là file ĐANG TỒN TẠI mà
 *     chưa Read trong session này → deny kèm hint. File MỚI (chưa tồn tại) → cho qua im lặng
 *     (Write file mới không cần Read, đừng nhắc thừa).
 *   - `--track` (PostToolUse Read): ghi path vừa Read vào seen-store của session.
 *
 * Nguyên tắc an toàn: FAIL-OPEN TUYỆT ĐỐI. Bất kỳ nghi ngờ nào (parse lỗi, thiếu session_id,
 * seen-store không đọc được, path lạ) → passthrough, để runtime lo. Hook này chỉ được phép
 * GIẢM friction, không bao giờ được chặn nhầm một edit hợp lệ.
 *
 * Tắt tạm: export READ_GUARD=off
 */
import { resolve, isAbsolute } from "node:path";
import { existsSync, mkdirSync, appendFileSync, readFileSync } from "node:fs";

const SEEN_DIR = resolve(import.meta.dir, ".seen");

function passthrough(): never {
  process.exit(0); // exit 0, không stdout → không can thiệp permission flow
}

function targetPath(input: Record<string, unknown>): string {
  // Edit/Write dùng file_path; NotebookEdit dùng notebook_path.
  return String(input?.file_path ?? input?.notebook_path ?? "");
}

function abspath(p: string, cwd: string | undefined): string | null {
  if (!p) return null;
  try {
    return isAbsolute(p) ? p : resolve(cwd || process.cwd(), p);
  } catch {
    return null;
  }
}

function seenFile(session: string): string {
  return resolve(SEEN_DIR, `${session}.txt`);
}

function recordRead(session: string, abs: string): void {
  try {
    mkdirSync(SEEN_DIR, { recursive: true });
    appendFileSync(seenFile(session), abs + "\n");
  } catch {
    /* tracking lỗi = không sao, PreToolUse sẽ fail-open */
  }
}

function hasSeen(session: string, abs: string): boolean {
  try {
    const raw = readFileSync(seenFile(session), "utf8");
    return raw.split("\n").includes(abs);
  } catch {
    return false; // chưa có store cho session này
  }
}

async function main(): Promise<void> {
  if ((process.env.READ_GUARD ?? "").toLowerCase() === "off") passthrough();

  let payload: any;
  try {
    payload = JSON.parse(await Bun.stdin.text());
  } catch {
    passthrough();
  }

  const session = String(payload?.session_id ?? "");
  const abs = abspath(targetPath(payload?.tool_input ?? {}), payload?.cwd);

  // ── PostToolUse Read tracker ────────────────────────────────────────────
  if (process.argv.includes("--track")) {
    if (session && abs) recordRead(session, abs);
    passthrough();
  }

  // ── PreToolUse guard ────────────────────────────────────────────────────
  // Fail-open ở mọi điểm không chắc chắn.
  if (!session || !abs) passthrough();
  if (!existsSync(abs)) passthrough();        // file mới → Write hợp lệ, không nhắc
  if (hasSeen(session, abs)) passthrough();   // đã Read trong session → cho đi

  process.stdout.write(
    JSON.stringify({
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision: "deny",
        permissionDecisionReason:
          `📖 read-guard: chưa Read \`${abs}\` trong session này. ` +
          `Read file đó trước rồi Edit/Write lại (tránh lỗi "File has not been read yet").`,
      },
    }),
  );
  process.exit(0);
}

main().catch(() => passthrough());
