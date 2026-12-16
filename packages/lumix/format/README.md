# lumix/format 0.1.0

Phần số học của chữ trên bảng: số rút gọn (1,2K), các phần của đếm ngược, giờ 12, ngày dương lịch (số ngày từ 1970, thứ,
số ngày trong tháng), làm tròn, phần trăm. **Hàm không trả hay nhận chuỗi được** (`script.py`: "hàm chỉ trả về void, int, fix,
bool, color, time hoặc enum"; biến chuỗi cục bộ cũng bị từ chối), nên gói trả các phần số và scene ghép chữ bằng `str`, `pad`,
`vnd`, `fixed` và `+` của lõi. Âm lịch để sau (cần `sys/clock`).
Chạy được trên card: cảnh thử dịch ra `.dpv` bằng `lumix.compiler-runtime/v2/tools/dpvm.py compile` (17/12/2026). Không dùng `el`, chuỗi qua hàm, `sys/`, native.

## API

| Hàm | Ý nghĩa |
|---|---|
| `enum Unit { plain, k, m, b }`, `fmt_short_unit(n)`, `fmt_short_whole(n)`, `fmt_short_frac(n)` | 1250 → k, 1, 2 ("1,2K"); `frac` -1 khi không hiện (2000 → "2K", 125000 → "125K") |
| `fmt_cd_days/hours/mins/secs/tenths(ms)`, `fmt_cd_total_hours(ms)`, `fmt_cd_ceil_secs(ms)` | phần của đếm ngược (ms âm = 0); giờ gộp ngày ("49:05:10"); giây làm tròn lên ("3, 2, 1") |
| `fmt_hour12(h)`, `fmt_pm(h)` | 0 → 12, 13 → 1; chiều |
| `fmt_days(y, m, d)`, `fmt_year/month/day(days)`, `fmt_weekday(days)`, `fmt_dim(y, m)` | số ngày từ 1970-01-01 và ngược lại; thứ 0 = Chủ nhật; số ngày của tháng |
| `fmt_round(n, step)`, `fmt_pct10(part, whole)`, `fmt_digits(n)` | làm tròn tới bội; phần nghìn của phần trăm (125 = 12,5 %); số chữ số |

## Công thức ghép chữ

```
let u: str(2) = "";                                  // biến chuỗi phải ở mức ngoài cùng
switch (fmt_short_unit(n)) { case Unit.plain: u = ""; case Unit.k: u = "K"; case Unit.m: u = "M"; case Unit.b: u = "B"; }
let fr = fmt_short_frac(n);
#so.text = str(fmt_short_whole(n)) + (fr >= 0 ? "," + str(fr) : "") + u;
#dem.text = str(fmt_cd_days(left)) + "d " + pad(fmt_cd_hours(left), 2) + ":" + pad(fmt_cd_mins(left), 2) + ":" + pad(fmt_cd_secs(left), 2);
#ngay.text = pad(fmt_day(d), 2) + "/" + pad(fmt_month(d), 2) + "/" + str(fmt_year(d));
```
Tiền: `vnd(n)` của lõi ("7.700.000"); làm tròn trước bằng `fmt_round(n, 1000)`.

## Chi phí (192x64)

Số rút gọn (3 hàm) 113 bước, đếm ngược 4 phần 50, năm + tháng + ngày 291. Cảnh thử `format-count.dom` (ghi 2 chữ mỗi khung):
202 tb, 209 tối đa. Thêm vào `.pdom`: ~2,5–3,4 KB. Bước đo bằng `packages/TESTS/run.py` trên runtime host (`rt_script`, mỗi nút cây một bước, trần 3000/khung). Card (`.dpv`) đếm theo bước nhảy lùi, lời gọi, syscall nên rẻ hơn nhiều.
