# MyOwnBrain

Bộ não cá nhân cho Claude Code: luật làm việc, memory, 11 vai agent.
Từ 10/11/2026 mọi thứ nằm trong `.claude/` cấp dự án (skill `brain-*`, vai `brain-*`, hook, rule),
nạp trong phiên `claude-brain`/`codex-brain` mở từ bất kỳ repo nào — không cài plugin, không cài toàn cục. Nội dung
(thân skill, thân agent) chỉ vào context khi được gọi bằng lệnh hoặc agent.

Theo một chuẩn brain dùng chung: các file
chuẩn (`CLAUDE.md`, `ABOUT-ME.md`, `ROLE-GUIDE.md`, `SKILLS.md`…) ở gốc repo là con trỏ về nội
dung thật — bảng đối chiếu ở `CLAUDE.md`.

## Cài lên một máy mới

### 1. Clone và chạy `install.sh`

    git clone https://github.com/Truonghioo4/myownbrain.git ~/Workspaces/MyOwnBrain
    zsh ~/Workspaces/MyOwnBrain/install.sh

Brain **không cài vào** `~/.claude`, `~/.codex`, `~/.agents` (theo chuẩn brain gốc: brain là
workspace riêng; đổi ngày 2026-11-10, kế hoạch và số đo ở `tickets/MyOwnBrain/BRAIN-ONLY/plan.md` —
chỉ có ở máy này). `install.sh` chỉ: thêm **một dòng** `source …/tools/brain-shell.zsh` vào
`~/.zshrc`, tắt auto memory cho phiên trơn, dọn bản cài toàn cục cũ nếu còn, cập nhật phần sinh của `AGENTS.md`.

**Nhiều máy:** clone ở đường dẫn nào, dưới user nào cũng được. `install.sh` ghi đường dẫn memory thật của
máy đó vào `.claude/settings.local.json` (gitignore), vì `autoMemoryDirectory` không nhận đường dẫn tương đối
— không có file này thì phiên lặng lẽ ghi memory ra ngoài brain. Dời chỗ clone thì chạy lại `install.sh`.
**Auto-sync bật riêng từng máy:** `bash tools/brain-sync.sh install`. Chưa bật thì commit ở máy đó nằm lại local.

### 2. Dùng: `claude-brain` và `codex-brain`

Đứng ở repo nào cũng gõ `claude-brain` (Claude Code) hoặc `codex-brain` (Codex). Phiên mở với **gốc ở brain** —
`CLAUDE.md`/`AGENTS.md`, `.claude/`, skill `brain-*`, 11 vai, hook, memory của brain đều có — còn
repo đang đứng được thêm bằng `--add-dir`. Với Claude Code, hướng dẫn và rule `paths:` của repo đó
do brain bơm vào. Với Codex, rule brain nằm trong `AGENTS.md` của brain; hướng dẫn riêng của repo
đích không tự nạp khi repo đó là thư mục phụ.

- Gõ `claude` / `codex` trơn là phiên **sạch**, không có gì của brain. Agent Orca mở bằng nút
  "new agent" cũng là phiên trơn — cần brain thì gõ `claude-brain`/`codex-brain` trong terminal của worktree.
- Mở lại phiên cũ: `claude-brain --resume` — phiên lưu dưới project của brain, không phải của repo đích.
- **Đánh đổi đã chốt (10/11/2026):** phiên gốc ở brain **không nạp** cấu hình cấp dự án của repo đích
  — `.claude/settings*.json` (hook guard, quyền), `.mcp.json`, `.claude/agents|commands|skills`,
  `.codex/` — vì cả hai nền chỉ đọc chúng ở gốc phiên; ngược lại luật của brain (hook,
  quyền) áp lên việc ở repo đích. `claude-brain`/`codex-brain` in cảnh báo liệt kê những thứ bị bỏ; việc cần
  guard/MCP/agent của repo (vd subscriptions có `guard-git`) thì mở `claude`/`codex` trơn trong repo đó.

Kiểm bằng `codex debug prompt-input` ở brain — lệnh này render đúng prompt Codex nhìn thấy mà **không gọi
model** (không chạy hook, nên rule và memory nạp qua hook không hiện ở đây).

Không còn plugin nên không còn namespace: skill và vai mang **tiền tố** `brain-` trong tên
(`/brain-commit`, vai `brain-dev`; Codex `$brain-commit`) — tránh đụng lệnh có sẵn `/doctor`,
`/memory` và skill cá nhân cùng tên. Codex thấy skill qua `.agents/skills/brain-*` (symlink tới
`.claude/skills/brain-*`).

**Codex khác Claude Code ở năm chỗ** — giới hạn nền tảng, không phải lỗi cài. Codex đọc `AGENTS.md`
viết tay riêng cho nó (luật chung chép giống hệt `CLAUDE.md`, cộng cách đọc skill viết cho Claude);
rule của brain (không khai `paths:`) nạp qua hook `SessionStart` cùng mục lục memory; trần nâng lên 64 KiB ở
`.codex/config.toml`. Mục lục memory nạp bằng hook `SessionStart` (`.codex/hooks.json` → `tools/codex-memory-hook.sh`), cùng cách Orca nạp `MEMORY.md` cho bot. Rule có `paths:` chưa có đường nạp ở Codex.

| Khác | Brain bù thế nào |
|---|---|
| 11 vai (`brain-dev`, `brain-qa-tester`, …) | Codex không định nghĩa vai bằng file, nhưng có `spawn_agent` (không tham số vai). `AGENTS.md` dặn: cần vai thì `spawn_agent` với message bảo đọc `.claude/agents/brain-<vai>.md` cùng skill trong `skills:` của nó |
| `/brain-flow`, `/brain-fix` | **Chưa bù.** Hai quy trình này gọi vai qua tool `Agent` của Claude; chưa port sang `spawn_agent`. `.agents/skills/` cố ý không có link cho chúng |
| **`.claude/rules/`** | Hook `SessionStart` in rule không khai `paths:` vào đầu phiên. Rule có `paths:` chưa có đường nạp (brain hiện không còn rule nào như vậy) |
| **Kênh `memory/`** | `autoMemoryDirectory` là cơ chế Claude Code. Hook `SessionStart` in `MEMORY.md` vào đầu mỗi phiên Codex mở trong brain; file topic Codex tự mở khi khớp. Memory native của Codex tắt hẳn. Ghi nguồn vẫn qua `$brain-memory`. `memory: user` của vai thì không sang |
| `AskUserQuestion` | Codex có `request_user_input` nhưng **chỉ trong Plan mode**. Ngoài Plan mode, bảng quy đổi dặn in lựa chọn đánh số rồi dừng chờ — một chỗ phủ mọi skill, kể cả skill chưa tự viết nhánh dự phòng |

### Memory cho Codex — hook `SessionStart`

`.codex/hooks.json` của brain gọi `tools/codex-memory-hook.sh`, in rule không khai `paths:` và
`memory/MEMORY.md` thành `additionalContext` mỗi lần mở phiên. Mỗi `CODEX_HOME` phải trust hook một lần: mở `codex-brain`, gõ
`/hooks`, duyệt. Chưa trust thì Codex bỏ qua im lặng. Memory native của Codex (`[features] memories`)
tắt ở `~/.codex/config.toml`; service xuất memory cũ gỡ 07/12/2026 (kẹt từ 16/11 vì chỉ nhận Codex 0.167).

### 2. Dựng lại vault — bắt buộc nếu cần secret

`.gitignore` chặn cả thư mục `/vault/`, nên **vault KHÔNG đi theo clone**. Máy mới sẽ thấy
`get-secret: command not found`, hoặc có lệnh mà mọi key trả rỗng — **đó là vault chưa dựng,
không phải mất token**.

**Cần `jq`** — `get-secret` phụ thuộc nó, macOS không cài sẵn: `brew install jq`. Thiếu `jq` thì
`get-secret` hỏng ở mọi key, rất dễ tưởng nhầm là vault sai.

Khuôn có sẵn trong git: **`vault-sample/`** — `get-secret` và
`secrets.example.json` đủ tên key, giá trị rỗng. Lệnh dựng ở `vault-sample/README.md`. Có
`secrets.json` từ máy cũ thì chép nó qua kênh an toàn (**KHÔNG** qua git, chat, email) thay cho
file mẫu; không có thì điền dần — key trống trả `[BLOCKED]`, đó là hành vi đúng.

`~/.local/bin` phải nằm trong `PATH`.

### 4. Trình duyệt — tuỳ chọn, chỉ khi cần test UI

Cài `@playwright/cli` (`npm i -g @playwright/cli`). `install.sh` tự dựng
`~/.playwright/cli.config.json` từ `.claude/skills/brain-playwright/cli.config.json` **nếu chưa có** —
không ghi đè file đang dùng. `vault/auth.json` (phiên đăng nhập Shopify) không đi theo clone:
đăng nhập lại trên máy mới rồi `playwright-cli state-save`. Bẫy:
`.claude/skills/brain-playwright/references/auth-state.md`.

### Kiểm sau khi cài

    get-secret --list                                 # nếu đã dựng vault
    # rồi mở shell mới, gõ claude-brain

Codex:

    cd ~/Workspaces/MyOwnBrain && codex debug prompt-input | grep -o 'brain-[a-z0-9-]*:' | sort -u    # 16 dòng

Thiếu `flow` và `fix`: hai skill này cố ý không có link trong `.agents/skills/`. `design` thì có: từ 4/11/2026 nó tự làm trọn trong phiên, không gọi vai.

## Gọi từ thư mục không liên quan repo

Manifest (plugin, `description`) nạp được bất kể cwd — đã verify (`claude plugin details
brain@skills-dir` từ `~/Downloads` vẫn hiện đủ `Skills (14)` *(số của lần probe cũ, nay là 18)*,
`Agents (11)`). Nhưng bước `load`
cần **liệt kê thư mục** (`knowledge/lessons/`) chứ không chỉ đọc một file — khi cwd nằm ngoài
repo brain, probe thật (`claude -p` từ `~/Downloads`, không thêm quyền) cho thấy tool liệt kê
thư mục (`Bash ls`, `find`) bị **chặn cứng**; các lệnh `Read` một file cụ thể vẫn chạy được bình
thường. Trong phiên tương tác thật, CLI thường hỏi quyền thay vì chặn cứng — bấm "cho phép" một
lần là qua; bước hỏi-quyền đó chưa tự verify bằng phiên tương tác thật, chỉ verify được nhánh
non-interactive.

Hai cách cấp quyền đọc thư mục repo từ nơi khác:
- **Tạm, theo từng phiên**: thêm `--add-dir /đường/dẫn/tới/MyOwnBrain` khi mở `claude`. Không
  đụng file cấu hình nào — nhất quán với mục *Cài* ở trên.
- **Lâu dài**: thêm đường dẫn repo vào `permissions.additionalDirectories` trong `settings.json`
  (user hoặc project). Cách này **có sửa `settings.json`** — khác với bước cài bằng symlink ở
  trên (vốn không cần sửa `settings.json`); đây là một bước cấp quyền **tuỳ chọn thêm**, không
  phải một phần bắt buộc để brain hoạt động.

## Dùng

| Việc | Lệnh |
|---|---|
| Gọi một vai | Nhờ Claude bằng lời tự nhiên, nêu tên subagent dạng namespaced, vd. "Dùng subagent `brain-dev` để review file X" — Claude tự gọi Agent/Task tool với `subagent_type: "brain-dev"` |

**Lưu ý dễ nhầm — hai chỗ namespace hoạt động khác nhau, không lẫn lộn:**
- Field `skills:` trong frontmatter của một file agent (chỗ agent khai "tôi dùng chung luật
  `rules`") — dùng **tên trần** (`rules`), không cần tiền tố `brain:`. Đây là dạng đã commit
  trong cả 11 file `.claude/agents/brain-*.md`.
- Gọi agent như subagent qua Task tool (`subagent_type`) — **bắt buộc dạng namespaced**
  (`brain-dev`). Tên trần (`dev`) bị CLI từ chối thẳng với lỗi `Agent type 'dev' not found`.

Hai quy tắc ngược nhau này đã verify bằng behavioral probe thật (không chỉ đọc tài liệu), lặp
lại trên nhiều agent khác nhau, không phải một lần ăn may.

**Cách gõ trong chat đã verify** (không phải suy đoán): `claude -p "@brain-dev hãy trích nguyên
văn ..."` — kết quả **0 lời gọi Agent/Task tool**, Claude tự đọc file bằng Bash/Read thay vì nạp
vai (`@` là mention file/thư mục của CLI, không phải cú pháp gọi agent). Ngược lại,
`claude -p "Dùng subagent brain-dev, hỏi nó trích nguyên văn ..."` (và bản tiếng Anh "Use the
brain dev subagent to ...") đều tạo đúng một lời gọi `Agent {"subagent_type": "brain-dev", ...}`
và vai trả lời đúng câu chỉ có trong thân file `.claude/agents/brain-dev.md`.

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| `.claude/skills/brain-*` | 17 skill (cạnh các skill chuẩn, không tiền tố). `rules` là nguồn chân lý duy nhất cho luật chung, 11 agent nạp qua `skills:`. `flow`, `fix`, `commit` là lệnh gõ tay (`/brain-flow` cho feature, `/brain-fix` cho bug, `/brain-commit` để commit); còn lại Claude tự gọi khi việc liên quan. `run-shopify-app`, `flow` (`inventory.sh` — máy đếm diff trước bước verify) và `design` (`tokens.mjs` — sinh CSS token từ DESIGN.md) là ba skill có `scripts/` chạy thật — `run-shopify-app` và `playwright` gộp từ repo `agent-skills` ngày 11/09/2026, repo đó nghỉ hẳn |
| `.claude/agents/brain-*.md` | 11 vai, mỗi file chỉ phần riêng |
| `.claude/rules/` | Rule tự nạp ở phiên `claude-brain` qua symlink `.claude/rules -> ../rules` — không cần gõ lệnh. Không khai `paths:` thì nạp ở **mọi phiên**; khai thì nạp khi chạm file khớp glob — file của repo đích (ngoài gốc phiên) không tự nạp, phải mở rule tay |
| `memory/` | Auto memory của Claude Code, trỏ vào đây bằng `autoMemoryDirectory` trong `.claude/settings.json` của brain để đi theo git (phiên trơn tắt auto memory). Bốn loại `user` `feedback` `project` `reference`; skill `memory` giữ luật ghi, `.claude/rules/memory-protocol.md` giữ bảng định tuyến |
| `vault/` | Kho secret — **bị `.gitignore` chặn, không thuộc repo, không đi theo clone** |
| `vault-sample/` | Khuôn dựng lại `vault/` — script + đủ tên key, **không có giá trị**. Có trong git |
| `install.sh` | Thêm dòng `source tools/brain-shell.zsh` (`claude-brain`/`codex-brain`) vào `~/.zshrc`, tắt auto memory cho phiên trơn, dọn bản cài toàn cục cũ (chỉ thứ trỏ vào repo này) |

## Rule tự nạp (`.claude/rules/`) và memory (`memory/`)

Hai kênh này **tự chạy**, không phải gõ lệnh.

**`.claude/rules/`** — mỗi file khai `paths:` là một glob. Claude đọc file khớp glob thì rule tự vào
context; không chạm thì tốn 0 token. File **không khai `paths:`** thì nạp ở **mọi phiên**, kể
cả phiên không liên quan repo nào — `.claude/rules/memory-protocol.md` cố ý dùng chế độ này để cổng
duyệt luôn có mặt, đổi lại là có mặt ở mọi phiên chứ không phải 0 token. Dùng cho **ràng buộc**
("dùng `ctx.req.body`"), còn **quy trình** thì vẫn thuộc về `skills/`.

Ba điều đã verify bằng hook `InstructionsLoaded` (không phải suy đoán):

| Kết quả đo | Hệ quả |
|---|---|
| `~/.claude/rules` là symlink vào repo này → **nạp bình thường** | Sync rule bằng git, `install.sh` lo phần link |
| `paths:` **không nhận đường dẫn tuyệt đối** — chỉ tương đối | Không scope được theo repo, chỉ theo **tầng** (`packages/functions/**`). Các app cùng layout thì một rule phủ được hết |
| Symlink rule vào `.claude/rules/` của **repo khác** → rule có `paths:` **không nạp** | Bị coi là external import. Đừng làm cách đó |

Viết rule bằng **giọng quy ước**, đừng viết như dữ kiện ("mã bí mật là X") — Claude coi dữ kiện lạ
xuất hiện giữa lượt là nội dung chèn đáng ngờ và sẽ từ chối dùng. Tránh brace `{a,b}` trong
`paths:`: có ngân sách 1.000 pattern, vượt là khớp **0 file mà không báo lỗi**.

**`memory/`** — `autoMemoryDirectory` trong `~/.claude/settings.json` trỏ vào đây, nên auto memory
nằm trong repo và đi theo `git push`. Hai điều phải biết:

- Đây là **một thư mục phẳng dùng chung cho mọi project**, không tách theo repo. Làm ở repo A
  vẫn thấy ghi chú của repo B.
- `MEMORY.md` chỉ là **mục lục**, trần **200 dòng / 25KB** dùng chung cả 16 project. Quá trần thì
  phần dư **im lặng không được nạp**. Nội dung dài để ở topic file (không trần).

Memory đi lên GitHub cùng repo — **soát nội dung trước khi push**.

## Sửa nội dung

Sửa file trong repo. Đã tự verify nhiều lần trong dự án này (không chỉ giả định): mọi **tiến
trình CLI mới** — `claude plugin details`, `claude -p ...` — luôn đọc lại toàn bộ nội dung (cả
`SKILL.md` lẫn `agents/`) từ đĩa mỗi lần gọi, không có cache/daemon giữ bản cũ. Bằng chứng này
chỉ chứng minh cho tiến trình mới; **chưa verify** một phiên tương tác đang chạy sẵn (không mở
tiến trình mới) có tự thấy nội dung `SKILL.md` mới khi gọi lại skill hay không. Đổi `agents/`
hoặc `plugin.json` thì cần `/reload-plugins` hoặc mở phiên mới để chắc chắn phiên tương tác đang
chạy thấy thay đổi.

## Gỡ

Xoá dòng `source …/tools/brain-shell.zsh` trong `~/.zshrc`. Phiên trơn không đụng brain nên không còn
gì khác phải gỡ. Muốn phiên trơn có lại auto memory thì bỏ `"autoMemoryEnabled": false` trong
`~/.claude/settings.json`.

## Kết quả xác minh (2026-09-09, Claude Code 2.1.226)

| Câu hỏi | Kết quả quan sát được |
|---|---|
| Tên lệnh thật | `/brain-load`, `/brain-lesson` — gọi thật qua `claude -p "/brain-load"`, CLI nhận diện và nạp đúng skill |
| Cú pháp `skills:` dùng tên trần hay namespace | **Tên trần** (`rules`). Đã test cả hai dạng bằng behavioral probe (subagent tự trích nguyên văn câu luật) — cả tên trần và `brain-rules` đều nạp được, bản commit dùng tên trần theo đúng thiết kế |
| Symlink + manifest có nạp không | Có. Từ `~/Downloads` (thư mục không liên quan repo), `claude plugin details brain@skills-dir` vẫn hiện đủ `brain 0.1.0`, `Skills (3)`, `Agents (11)` *(số của 09/09)*. Gọi thật `claude -p "/brain-load"` từ `~/Downloads` (kèm `--add-dir` trỏ vào repo, không dùng `--permission-mode bypassPermissions`) đọc đúng `knowledge/profile.md`, `.claude/skills/brain-rules/SKILL.md`, và dựng đúng mục lục 2 bài học |

Ba câu hỏi mở ở mục 9 của tài liệu thiết kế — **cả ba đã trả lời được**, đúng các dòng trong
bảng trên (tên lệnh thật, cú pháp `skills:`, symlink + manifest có nạp).

## Dùng máy khác

Clone repo, chạy lại lệnh symlink với đường dẫn mới. Không có gì phụ thuộc đường dẫn tuyệt đối
trong nội dung `skills/`, `agents/`.

**Trừ một thứ: `vault/` không đi theo repo.** `.gitignore` chặn cả thư mục, nên clone về là
không có nó. Máy mới sẽ thấy `get-secret: command not found`, hoặc có lệnh mà mọi key trả rỗng —
**đó là vault chưa dựng, không phải mất token**. Dựng lại từ khuôn `vault-sample/` — lệnh ở
`vault-sample/README.md`.

**Trình duyệt (tuỳ chọn, chỉ khi cần test UI).** `install.sh` lo phần này: nó dựng
`~/.playwright/cli.config.json` từ `.claude/skills/brain-playwright/cli.config.json` (thay
`__BRAIN_ROOT__` bằng đường dẫn thật) **nếu file chưa có** — không ghi đè bản đang dùng. Chỉ còn
một việc tay:

    npm i -g @playwright/cli

Config để ngoài repo vì đường dẫn trong đó phải **tuyệt đối**: CLI resolve theo thư mục đang
đứng chứ không theo file config, ghi tương đối là chạy ở chỗ khác sẽ trỏ sai mà **không báo lỗi**.
`headless: false` là **bắt buộc** cho `admin.shopify.com` — Cloudflare chặn headless.

Giữ **một** bản config duy nhất là file template trong `.claude/skills/brain-playwright/`; đừng chép giá
trị config sang chỗ khác, các bản sao sẽ lệch nhau. Bẫy đầy đủ:
`.claude/skills/brain-playwright/references/auth-state.md`.
