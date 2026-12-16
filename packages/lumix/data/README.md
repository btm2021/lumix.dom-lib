# lumix/data 0.1.0

Lib hệ thống: cửa vào dữ liệu người dùng (ADR-0156). Việc của lib: **lịch fetch** HTTP/HTTPS qua `sys/net` (mỗi job một chu
kỳ, một yêu cầu mỗi lúc, giữ trần tần suất của card ở phía script nên cảnh không bao giờ nhận `E_RATE`/`E_BUSY` do chính nó,
thử lại có trần với thời gian chờ tăng gấp đôi, trạng thái, tuổi dữ liệu); **giá trị có kiểu** với NaN và mặc định; lỗi
không bao giờ làm dừng cảnh (mọi chỉ số job ngoài miền được chặn, không chia, không tràn mảng).

Phần ở lại cảnh: lời gọi nhận **tên data** hay **chuỗi** (`get`, `post`, `pick`, `add`, `subscribe`, `age`, `request`,
`board.text`). Lý do: module `.djs` không khai `data` (chỉ mẫu được), hàm `.dpv` không nhận chuỗi (`sref: not lowered yet`).
Lib nhận kết quả số của chúng (`dt_sent(j, get(...))`).

## API

| Hàm | Ghi chú |
|---|---|
| `DT_NAN` | -2147483648: chưa có số / không đổi được (cũng là `NA_VALUE` của `sys/board`) |
| `DT_E_NA` .. `DT_E_PATH` | -1..-10, mã lỗi mục 2 ADR-0156 |
| `dt_job(period, tries, backoff)` → id | ≤ 8 job; tới hạn ngay; `period` 0 = một lần; sau lỗi thử lại sau `backoff`, 2×, 4×... (trần = chu kỳ, 60 s với job một lần), `tries` lần liên tiếp rồi chờ kỳ sau (job một lần: dừng) |
| `dt_step()` | gọi **một lần mỗi khung, trước** `dt_due`: đọc kết quả yêu cầu đang chạy (`status()`), chọn job được gửi |
| `dt_due(j)` | `true` ở khung job `j` được gửi: gọi `get/post` rồi `dt_sent(j, kết quả)` |
| `dt_sent(j, rc)` | `rc` = trả về của `get/post`; 0 = card nhận việc, âm = lỗi ngay (tính là một lần thử) |
| `dt_done(j)` | `true` đúng một khung khi job xong 2xx: `pick()` thêm trường từ cùng phản hồi ở đây |
| `dt_ok(j)` `dt_status(j)` `dt_fails(j)` | lần xong cuối là 2xx; mã HTTP / lỗi âm / `DT_NAN` chưa có; số lần lỗi liên tiếp |
| `dt_age(j)` `dt_fresh(j, max)` | thời gian từ lần thành công cuối (-1ms chưa có); thành công trong `max` |
| `dt_busy()` `dt_running(j)` | có yêu cầu trên card; của job `j` |
| `dt_kick(j)` `dt_pause(j, on)` | gửi ngay (nút làm mới, `command`), đánh thức job một lần đã xong; tạm dừng / chạy lại |
| `dt_isnan(v)` `dt_or(v, def)` `dt_check(v, lo, hi)` | NaN?; `v` hoặc mặc định; `v` trong miền hoặc `DT_NAN` |

**Kiểu theo khai báo.** Khai `data x: int = -2147483648` (hay `fix`): cửa dữ liệu của card đổi chuỗi sang số **chặt** (cả chuỗi
phải là số; `fix` nhận phần lẻ); chuỗi không phải số thì giữ giá trị cũ. Vậy `dt_isnan(x)` = chưa từng có số hợp lệ, và giá trị
cuối được giữ khi fetch lỗi hay nguồn gửi rác (cache giá trị cuối có sẵn trong trường `data`). Khai `str(n)` khi cần chữ;
`num(s)` của lõi đọc lỏng (dừng ở ký tự không phải số): kiểm chặt trong cảnh bằng `str(num(s)) == s ? num(s) : DT_NAN`.

**Giới hạn firmware được tôn trọng:** 1 kết nối toàn card (lib chỉ cho một job bay mỗi lúc, chờ `status()` ≠ 0; quá 12 s thì
`cancel()`, tính `E_TIMEOUT`); xô 4, nạp 1 / 5 s (lib nạp 1 / 5,2 s, `E_RATE` từ card thì xô về 0); thân 16 KB và chuỗi ≤ 95 B
vào `data` là việc của card (`pick` theo đường `a.b[2].c` hoặc mảnh `#đường` trong URL); `add(url|header|body)` gọi ngay trước
`get/post` trong cùng khung. Kênh đẩy xuống (`subscribe`) không cần job, không tốn lượt fetch: dùng `stale()` / `age()` trên
trường đó.

## Ví dụ

```
import { get, pick } from "sys/net";
import { subscribe } from "sys/data";
import { dt_job, dt_step, dt_due, dt_sent, dt_done, dt_fresh, dt_isnan } from "lumix/data";
param url_gia: str(96) = "https://api.example.com/gold.json#sjc.ban" "URL giá vàng";
data ban: int = -2147483648;           // DT_NAN tới khi có số hợp lệ; chữ không phải số: giữ giá trị cũ
data mua: int = -2147483648;
data tin: str(96) = "" stale 30min;    // kênh đẩy xuống, không cần fetch
let jg = -1;
function init() {
  jg = dt_job(5min, 3, 10s);           // mỗi 5 phút; lỗi thì thử lại sau 10 s, 20 s, rồi chờ kỳ sau
  subscribe(tin, "tin");
}
function update(dt: time) {
  dt_step();
  if (dt_due(jg)) { dt_sent(jg, get(ban, url_gia)); }
  if (dt_done(jg)) { pick(mua, "sjc.mua"); }      // trường thứ hai từ cùng phản hồi
  gia.text = dt_isnan(ban) ? "--" : vnd(ban) + (dt_fresh(jg, 15min) ? "" : " *");
  dong.text = stale(tin) ? "" : tin;
}
```

## Chi phí (192x64, runtime host `rt_script`, một nút cây một bước)

| Gì | Bước |
|---|---|
| `dt_step()` + `dt_due` + `dt_sent`, 1 job | 36 tb / 122 tối đa |
| như trên, 8 job | 72 tb / ~500 tối đa (khung kết thúc yêu cầu + chọn job) |
| cảnh thử `data-fetch.dom` (3 job, ghi 5 chữ mỗi khung) | 342 tb / 601 tối đa |
| `data-rate.dom` / `data-retry.dom` | 159 / 353; 91 / 198 |

Đo bằng `packages/TESTS/run.py` (1000 khung) với `sys/net` giả tất định (bản sao runtime của agent: `clock()` = 10:00:00 +
now; yêu cầu k xong sau 300 ms: 200, 503, hết giờ 10 s, 200...; URL có "fast" luôn 200, "fail" luôn 503). Card (`.dpv`) rẻ hơn;
chưa đo trên card. `.dpv` của `data-fetch.dom`: 3 980 B. Chỉ hàm được dùng vào `.pdom`.
