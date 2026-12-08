# Chỉ dùng subagent khi anh yêu cầu

08/12/2026. Anh chốt: "bỏ agent-topology.md đi, chỉ khi nào anh yêu cầu thì hãy dùng subagent".

## Vì sao

Đo 40 phiên gần nhất ở brain: 17 phiên gọi subagent, 153 lượt, `general-purpose` 107 (70%); 5 phiên chiếm 85 lượt.
Gốc: ngưỡng L2 của `agent-topology.md` (*"≥2 câu hỏi đọc độc lập, hoặc cần mắt chưa thấy lập luận"*) khớp gần
mọi câu "đọc hiểu sâu", "review lại"; luật không chặn giao việc ghi (dịch, nén, migrate hàng loạt); review
mắt mới không có trần vòng (một phiên chạy 6 vòng × 2 reviewer).

## Đã đổi

- Xoá `.claude/rules/agent-topology.md` (thay quyết định `2026-11-11-dieu-phoi-agent.md` phần bậc L0–L4).
- `CLAUDE.md` §Riêng Claude Code và `AGENTS.md`: chỉ dùng subagent khi anh yêu cầu. Gọi `/brain-flow`,
  `/brain-fix` tính là yêu cầu. Ngoại lệ `web-fetch` để đọc URL.

- `orcabots-orchestrator` §1: việc phụ sang phiên khác, subagent chỉ khi anh yêu cầu.

## Giữ nguyên (anh chốt)

- Plugin superpowers bật global: tin `CLAUDE.md` đè được hook "MUST invoke skill"; xem lại khi đo.
- Agent teams (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`, `teammateMode: auto`): không tự gọi agent, giữ để dùng khi anh cần.

## Đánh đổi

- Đọc khối lớn sẽ đổ thẳng vào context phiên chính, phiên dài hơn, compact sớm hơn.
- Mất "mắt chưa thấy lập luận" khi review; anh cần thì gọi tên.
- "Vai không gọi vai" còn trong `brain-flow` (dòng 32). "Không đặt `name` cho vai `brain-*`" mất chỗ ghi
  (từng gây mất `skills:` khi spawn có `name`, xem `2026-11-11-dieu-phoi-agent.md`).

Review: 08/03/2027 — chạy lại script đếm lượt Agent trong transcript, xem có cần nới không.
