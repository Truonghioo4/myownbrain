# Nối các repo bot trên máy mới

Git đồng bộ SOUL, memory và skills. Mỗi Orca local cấp UUID riêng và lưu UUID cùng quyền gọi bot trong `bot.json`, file này được Git ignore.

1. Clone các repo `akashi-bot`, `aomine-bot`, `midorima-bot`, `momoi-bot`, `murasakibara-bot` và `kise-bot` vào cùng một thư mục. Mặc định dùng `~/Workspaces/bot`.
2. Tạo các bot cần dùng trong Orca local với tên `Akashi (Reviewer)`, `Aomine (Dev)`, `Midorima (Tester)`, `Momoi (BA)`, `Murasakibara (DevOps)`. Nếu dùng Kise, tạo thêm `Kise (Designer)`. Chọn agent và model trong Orca.
3. Khi các bot rảnh, chạy lệnh dưới từ checkout MyOwnBrain. Nếu clone vào chỗ khác, truyền cùng `--repo-root <thư-mục>` cho hai lần gọi script nối.

   ```sh
   python3 tools/orca-bots-link.py
   python3 tools/orca-bots-link.py --apply
   python3 tools/orca-bots-check.py
   ```

Lần chạy đầu in các link dự kiến. Với `--apply`, script giữ nguyên ID của từng bot local, chuyển home cũ vào thư mục backup mà script in ra, rồi trỏ home sang repo. Script đặt `SOUL.md` ở chế độ chỉ đọc vì Git không giữ quyền này khi clone. Khi chạy lại, repo đã nối được nhận diện theo link và ID.

Đăng ký repo app trong Orca để tìm worktree theo Git remote. Riêng môi trường ứng dụng, quyền truy cập đường dẫn và connector được cấu hình trên máy đang chạy bot. Với Claude Code, nếu cần mở rộng quyền đọc/ghi tới một worktree, khai báo đúng đường dẫn trên máy đó trong cấu hình local hoặc dùng `/add-dir`. [Claude Code — Working directories](https://code.claude.com/docs/en/permissions#working-directories)

Nếu MyOwnBrain nằm ngoài `~/Workspaces/MyOwnBrain`, đặt `BRAIN_ROOT` trong môi trường chạy bot cho các công cụ cần đến checkout này. Kise cần các MCP thiết kế được cấu hình tại máy chạy bot.
