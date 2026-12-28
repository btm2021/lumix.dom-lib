# Hợp đồng 5 lib hệ thống (28/12/2026)

Lib chỉ giữ thứ chạm card hoặc dữ liệu thật: `lumix/time`, `lumix/board`, `lumix/data`, `lumix/interact`, `lumix/game`. Viền, nền, hiệu ứng, chữ diễn là việc của khối và kho mẫu.
Hàm hệ thống của firmware: ADR-0156 (`lumix.firmware-One/docs/adr/0156-*.md`), bảng số ở `lumix.compiler-runtime/dom/script.py` `NATIVES`. Bản đứng thay trên máy: `lumix.compiler-runtime/v2/web/natives.h`.

## Một gói
`packages/lumix/<tên>/`: `index.djs`, `lumix.json`, `README.md` (tiếng Việt, ngắn), `test.dom` (cảnh thử, 192x64). Mã và chú thích trong mã: tiếng Anh.
- **Viết mới.** Không chép, không import gói cũ của lumix.dom-lib. Được đọc để biết bài toán.
- Hàm xuất có tiền tố của lib: `t_` time, `b_` board, `d_` data, `i_` interact, `g_` game. Tham số và kết quả là int, bool hoặc str. Không float.
- Gọi được từ script của canvas lẫn script chung của cảnh. Mỗi script là một bản riêng của lib, không chia sẻ trạng thái: lib có trạng thái thì ghi rõ trong README.
- Giá trị chưa có (chưa có giờ, không đo được, mất mạng): hàm `_ok` riêng trả false, trường chữ hiện `--`. Không bao giờ hiện số sai.
- Nhẹ: hàm đọc giá trị ≤ 60 bước mỗi lần gọi; việc nặng chỉ làm khi giá trị đổi.

## lumix.json
```json
{"name": "lumix/time", "version": "1.0.0", "lang": "2.0", "script": "index.djs", "description": "<một câu tiếng Việt>",
 "fields": {"gio": {"expr": "t_ok() ? pad(t_hour(), 2) : \"--\"", "widest": "88", "chars": "0123456789-", "name": "Giờ (00-23)"}}}
```
`fields`: những gì người làm mẫu viết thẳng trong câu chữ, dạng `{gio}:{phut}`. Tên: chữ thường không dấu, số, gạch dưới; không trùng giữa các lib.
- `expr`: biểu thức kiểu str, dùng hàm xuất của chính lib đó và hàm có sẵn của ngôn ngữ (`str`, `pad`, `+`, `? :`). Trình dịch KHÔNG cho hàm trả về str, nên lib trả int / bool, còn ghép chuỗi nằm trong `expr`: `t_ok() ? pad(t_hour(), 2) : "--"`. Chữ lấy từ danh sách (thứ, buổi) cũng viết bằng `? :` trong `expr`.
- Giá trị tới muộn dạng chữ (tên card, IP, tên Wi-Fi) không có `expr` mà có `data` (kiểu khai báo, ví dụ `str(48)`) và `ask` (hàm xuất nhận trường data đó): máy tự khai `data`, gọi `ask` lúc mở cảnh rồi mỗi 30 giây, và hiện đúng trường data ấy; chưa có thì `--`. Bỏ `chars` nghĩa là mọi ký tự ASCII và tiếng Việt.
- `widest`: chuỗi rộng nhất có thể hiện, để máy chừa chỗ và chọn cỡ chữ. `chars`: mọi ký tự có thể hiện.

## Engine (lumix.ads-factory/engine) dùng lib
- Khối gọi hàm xuất của lib thì máy tự thêm `import` vào script của khối đó. Máy đọc danh sách hàm xuất từ `index.djs`, không có bảng viết tay.
- Câu chữ có `{trường}` thành chữ sống: dàn theo `widest`, phông chỉ kèm ký tự trong `chars`, script chung chỉ ghi lại khi giá trị đổi.

## Làm việc
- Gói tìm theo `LUMIX_PACKAGES`, rồi `dom/packages` của trình dịch, rồi kho này. Test: `python3 -B test.py`.
- Kết quả đo ghi đúng số đo được; không đo được thì ghi THIẾU.
