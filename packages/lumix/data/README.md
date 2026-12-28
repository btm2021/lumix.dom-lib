# lumix/data

Đưa số liệu thật vào mẫu. Toàn int 32 bit. Mỗi script có một bản lib riêng (trạng thái không chia sẻ), nên tải, đọc và hiện số trong **cùng một script**.

## Cảnh phải khai

```
import { d_fetch, d_feed, d_old, d_set_old } from "lumix/data";
data vang: str(96) = "" stale 15min;   // để "", không để số mẫu
let vang_s: str(32) = "";              // hàm nhận str không nhận thẳng tên data
function update(dt: time) {
  d_fetch(0, vang, "https://.../gia#data.sjc", 300);
  d_set_old(0, d_old(vang, 900));
}
on("data:vang", co_vang);
function co_vang() { vang_s = vang; d_feed(0, vang_s, 1); }
```
Đẩy xuống (REST/LRT2): thêm `import { subscribe } from "sys/data";` và trong `init()` của mẫu viết `let r: int = subscribe(vang, "gold.sjc");` (compiler bắt buộc gọi ngay trong `init`, lib không bọc được). Không `subscribe`/`d_fetch` thì không có tuổi (`d_age_s` = -1).

## Hàm (k = 0..3)

| Hàm | Việc |
|---|---|
| `d_fetch(k, d, url, every_s): bool` | gọi mỗi khung; true ở khung nhận mã 2xx. Một yêu cầu một lúc, cách nhau ≥ 5 s (≤ 12/phút), `every_s` kẹp 5..86400, lỗi thì thử lại sau 10, 20, 40... tối đa 600 s; `E_RATE`/`E_BUSY` thử lại sau 5 s |
| `d_fails(k)`, `d_code(k)` | số lần lỗi liền nhau (tối đa 7); mã HTTP hoặc lỗi `sys/net` gần nhất |
| `d_age_s(d)`, `d_old(d, max_s)` | giây từ lần đổi cuối (-1 chưa có); cờ cũ |
| `d_num(s, scale): int`, `d_ok()` | đọc chữ thành số nguyên × scale; luôn kiểm `d_ok()` |
| `d_feed(k, s, scale): bool`, `d_push(k, v)` | đọc rồi thêm vào chuỗi k / thêm số sẵn có |
| `d_has(k)`, `d_set_old(k, bool)` | có số dùng được; đánh dấu cũ |
| `d_last(k)`, `d_prev(k)`, `d_scale(k)` | số hiện tại, số khác gần nhất trước đó, hệ số |
| `d_trend(k)`, `d_change(k)` | -1/0/1; thay đổi theo phần mười phần trăm (12 = +1,2%), kẹp ±99999, trước đó là 0 thì 0 |
| `d_count(k)`, `d_at(k, i)`, `d_bar(k, i)` | tối đa 32 số, i = 0 cũ nhất; `d_bar` chia 0..1000 (phẳng = 500, ngoài chuỗi = -1). Lib không vẽ |
| `d_whole(v, scale)`, `d_dec(v, scale)` | phần nguyên (không dấu); `scale + phần lẻ`. Scale là luỹ thừa của 10 |
| `d_unit(v)`, `d_whole_s(v)`, `d_tenth_s(v)` | dạng rút gọn: 0 / 1 Tr / 2 Tỷ, phần nguyên (có dấu), một số lẻ |
| `d_pages(n, per)`, `d_page(n, per, hold_s)`, `d_item(n, per, page, row)` | lật trang; `d_item` trả -1 cho dòng trống |

Định dạng: hàm script không trả được str, nên ghép bằng hàm có sẵn (xem `fields` trong `lumix.json`): `vnd(v)` cho 1.234.567. Trường có sẵn: `so`, `so2`, `so_gon`, `so_pt`, `so_huong` (`+ - =`).

## Đọc số
- Có cả `.` và `,`: dấu cuối là dấu thập phân. Một loại lặp lại: dấu nghìn.
- Đúng một dấu, sau nó 3 chữ số, trước nó 1..3 chữ số khác "0..": dấu nghìn (`85.500` = 85500; `85.5` = 85,5; `0.125` = 0,125). API trả số lẻ đúng 3 chữ số (`1.234`) sẽ bị đọc là 1234.
- Cho phép dấu `+ -`, khoảng trắng hai đầu, `%` cuối. Rác, rỗng, `1e5`, ngoài ±2147483647 sau khi nhân: không hợp lệ.
- Số lẻ dư được làm tròn (tính tối đa 6 chữ số lẻ).

## Lưu ý
- `data` nhận giá trị **giống hệt** lần trước thì không gọi `on("data:…")`: chuỗi số là các lần **đổi** giá, không phải mỗi lần tải.
- URL ≤ 96 byte. Thêm trường từ cùng phản hồi: `pick` của `sys/net` khi `d_fetch` trả true.
- Trình dịch không cho kết quả gọi hàm làm đối số của `emit`/hàm `sys/`: gán biến tạm trước.

## Đề xuất khai nguồn trong bản ghép của xưởng (chưa làm trong engine)

```json
{"nguon": {"vang": {"url": "https://.../gia#data.sjc", "kenh": "gold.sjc", "moi": 300, "cu": 900, "he_so": 1, "mau": "85.500"}}}
```
Mỗi nguồn (tối đa 4, k theo thứ tự) sinh đúng đoạn khai ở trên: `data`, biến `_s`, `d_fetch` nếu có `url`, `subscribe` nếu có `kenh`, `on("data:…")` với `he_so`, `d_set_old` nếu có `cu`. `mau` chỉ để dàn chữ và xem trước, không làm giá trị mặc định trên card.
