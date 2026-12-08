---
type: decision
date: 2026-11-11
owner: "[[Nguyễn Đình Trường]]"
reversibility: two-way
review_date: 2027-02-11
---

# Decision: Giữ agent teams, giới hạn flow/fix cho task, dùng luật bậc cho việc khác

> **Đã thay một phần (08/12/2026):** luật bậc L0–L4 và `agent-topology.md` bị bỏ; nay chỉ dùng subagent khi
> anh yêu cầu — xem [[2026-12-08-chi-dung-subagent-khi-anh-yeu-cau]].

## Context

Báo cáo `50-learning/research/reports/Điều phối đa agent cho brain.md` đo 109 phiên tương tác (05/10–11/11/2026): brain-flow/fix chỉ chiếm 14% số phiên nhưng ngốn 46,8% chi phí. Báo cáo đề xuất tắt agent teams vì spawn có `name` thành teammate và mất `skills:`. Kế hoạch AGENT-ORCH (Task 1–7) đã sửa các chỗ chạy sai và dựng luật; Task 8 chốt quyết định và mốc đo.

## WHY

- Probe Task 1 (`tickets/MyOwnBrain/AGENT-ORCH/probe.md`): chỉ spawn `brain-*` có `name` mới thành teammate và mất `skills:`; spawn không `name` vẫn nạp đủ. Rule `agent-topology.md` cấm đặt `name`, nên lỗi được chặn ở nguồn mà không phải tắt tính năng.
- Anh còn dùng teams cho việc khác; tắt biến `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` và `teammateMode` mất khả năng đó để vá một lỗi đã vá bằng rule.
- Đòn bẩy chi phí nằm ở việc giữ việc nhỏ ngoài dàn vai: flow/fix chỉ cho task có ticket (4 chế độ BUILD/REVIEW-BOT/VERIFY/CLARIFY, cổng xác nhận AC), việc còn lại theo luật bậc L0/L1/L2/L4.
- flow-guard đã chặn Bash/codegraph đọc source của orchestrator (replay 662 lệnh: 31 deny, 0 deny nhầm lớp được bảo vệ, bắt 13/13) và đã bật, nên không cần luật mềm thêm.
- Saved workflow cho L3 chưa có số đo nào cho thấy điều phối còn tốn nhiều lượt.

## Alternatives considered

- **Tắt agent teams** (đề xuất của báo cáo): Rejected because: anh chốt giữ; lỗi mất `skills:` đã xử lý bằng rule không đặt `name` và roles tự nạp brain-rules.
- **Saved workflow cho L3**: Rejected (gác lại) because: chưa có số đo; xét lại khi mốc đo 2026-12-09 cho thấy điều phối vẫn tốn nhiều lượt.
- **Hook UserPromptSubmit nhắc bậc, prompt-hook gọi LLM phân loại bậc**: Rejected because: rule nạp mọi phiên đã đủ, thêm hook là nhiễu và tốn token.
- **Đường XS mới / tách task theo độ nặng**: Rejected because: XS chưa chạy lần nào, chỉ 1/16 ticket booking đếm được sửa ≤3 file.

## Tradeoff accepted

- Teams vẫn bật: nếu có phiên spawn nhầm có `name`, vai đó vẫn mất `skills:` im lặng; chỉ có rule và log hook (`private/telemetry/`) bắt được, không có chặn cứng.
- Không có saved workflow: L3 vẫn do orchestrator tự điều phối từng lượt, tốn lượt anh hơn nếu workflow sẽ tự chạy được.
- Codex mới có vai thật qua `.codex/agents/` sau khi anh trust hook trong `/hooks`; đến lúc đó 0/30 spawn dùng `agent_type` vẫn có thể tiếp diễn.

## Reversibility

- two-way door. Bật/tắt teams là một biến env + một key settings; luật bậc là một file rule; hook và flow-guard có công tắc. Revert chỉ tốn vài phút sửa config.

## Review

- **Review date**: 2027-02-11
- **Đo lại**: huỷ (07/12/2026, anh chốt — brain giờ chủ yếu để research); `tools/agent-metrics/` đã xoá, lấy lại bằng git nếu cần.
- **Mốc đo 11/11** (để so sánh):
  - Tỷ lệ chi phí flow/fix: 47% (46,8%) tổng chi phí phiên tương tác.
  - Trung vị 113 lượt anh mỗi lần flow/fix.
  - LB 14/23, FB 6/30 (từ bảng rà 30 ticket, cột `lb`/`fb` của `tickets.py`).
  - flow-guard deny: 4.
  - Codex `agent_type`: 0/30 spawn.
- **Success criteria** (2026-12-09 rồi 2027-02-11): tỷ lệ chi phí flow/fix giảm so với 47% mà số phiên single không tụt; trung vị lượt anh/lần giảm dưới 113; không còn teammate mất `skills:` trong log hook; Codex spawn có `agent_type` brain-* sau khi trust hook. Nếu lượt anh vẫn cao thì xét saved workflow cho L3.
