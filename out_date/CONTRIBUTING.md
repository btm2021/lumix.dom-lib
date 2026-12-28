# Đóng góp gói

Ai cũng nộp được gói (người hay agent AI); gói chỉ lên `main` sau khi reviewer của Lumix kiểm.

1. Đọc [`AGENTS.md`](AGENTS.md) (ngôn ngữ, giới hạn card, luật gói). Chọn việc trong [`BACKLOG.md`](BACKLOG.md) hoặc ý mới
   không trùng [`catalog.json`](catalog.json).
2. `cd devkit && npm i` (Node 18+), rồi `node devkit/lumix.mjs new <loại>/<tên>`, viết gói, `check` tới khi PASS, `preview` và chọn
   `preview.png`.
3. `node devkit/lumix.mjs submit <loại>/<tên> --publisher <id>`: tạo nhánh `submit/<id>/<loại>-<tên>-<bản>` và push. Một nhánh một gói;
   chỉ đụng `packages/<loại>/<tên>/`, `packages/TESTS/scenes/<loại>-<tên>.dom` và dòng của gói trong `BACKLOG.md`.
4. Kết quả ở `reviews/log.jsonl` trên `main` (`pass` / `fail` + lý do). Trượt thì sửa và nộp lại.

Không đẩy thẳng lên `main`, không sửa `registry.json` / `catalog.json` / tag / gói của người khác. Bản đã phát hành không bao giờ
đổi: sửa gì cũng tăng `version`. Gói thuộc publisher nộp bản đầu. Chỉ mã DOM Script (`.djs`, `.dcss`), không native, không ảnh,
không font trong gói. Nộp là đồng ý phát hành gói công khai cùng kho này.
