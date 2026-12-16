# lumix/calendar 0.1.0

Ngày tháng cho bảng hiệu: hôm nay từ `sys/clock` (`date()` yyyymmdd, `weekday()` 0 = thứ Hai, `lunar()` mmdd âm lịch, +10000 khi tháng nhuận), phép tính lịch dương bằng số nguyên (số ngày từ 1970, số ngày của tháng, thứ của một ngày bất kỳ, cộng ngày), và hai kiểu vẽ: lưới tháng và tờ lịch để bàn có ngày âm. Chữ số lớn của tờ lịch dùng `clk_dot2` của `lumix/clock`.

Chỉ số nguyên / số cố định, không native riêng, tất định (cùng input, cùng seed: cùng khung). Dịch được cả `.pdom` (runtime cây) lẫn `.dpv` (VM của card, `dpvm.py compile`). Native `sys/` gói gọi: 65, 66, 70. Cần: `lumix/clock@0.1.0`.

## Ví dụ

```html
<scene size="192x64">
<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { cal_tick, cal_month, cal_month_head } from "lumix/calendar";
function update(dt: time) { cal_tick(); }
function draw() {
  clear(#000000);
  cal_month(2, 8, 27, 9, #ffffff, #ff4040, #000000, #ffcc00);   // fills (today's cell) first
  cal_month_head(2, 0, 27, #8080ff, #ff4040);                    // then text only
}
</script>
```

(Ví dụ trên đã dịch thử qua `prepare.py --pdom 3` và `dpvm.py compile`.) Cảnh test đầy đủ: `packages/TESTS/scenes/calendar-month.dom`, `packages/TESTS/scenes/calendar-sheet.dom`.

## API

| Hàm / hằng | Mô tả |
|---|---|
| `cal_tick()` | Reads today from the card. Call from update() (3 native calls when the day changes, 1 otherwise). |
| `cal_ok(): bool` | The card has the date. |
| `cal_changed(): bool` | The day changed at the last cal_tick(). |
| `cal_ymd(): int` | Today yyyymmdd (0 without time), year, month 1..12, day 1..31, weekday 0 Monday .. 6 Sunday. |
| `cal_y(): int` | (như trên) |
| `cal_m(): int` | (như trên) |
| `cal_d(): int` | (như trên) |
| `cal_wd(): int` | (như trên) |
| `cal_lm(): int` | Lunar month 1..12 and day 1..30 of today (0 when the card has no lunar date); leap month flag. |
| `cal_ld(): int` | (như trên) |
| `cal_leap(): bool` | (như trên) |
| `cal_days(y: int, m: int, d: int): int` | Days since 1970-01-01 of a civil date (proleptic Gregorian, month 1..12). |
| `cal_civil(z0: int): int` | yyyymmdd of day number z (inverse of cal_days). |
| `cal_add(ymd0: int, n: int): int` | yyyymmdd n days after (n < 0: before) yyyymmdd ymd0. |
| `cal_wd_of(y: int, m: int, d: int): int` | Weekday of a date, 0 Monday .. 6 Sunday (as weekday()). |
| `cal_dim(y: int, m: int): int` | Days in month m (1..12) of year y. |
| `cal_view(y: int, m: int)` | Month shown by cal_month(): y, m (1..12); cal_view(0, 0) follows today. |
| `cal_view_shift(n: int)` | Moves the shown month by n months (from today's when following today). |
| `cal_view_y(): int` | Year and month shown by cal_month(). |
| `cal_view_m(): int` | (như trên) |
| `cal_month(x: int, y: int, cw: int, ch: int, ink: color, sun: color, hi_ink: color, hi_bg: color)` | Month grid: 7 columns (Monday first) x 6 rows of cw x ch px cells at x, y; day numbers in ink, Sundays in sun, today in hi_ink on a hi_bg cell. 42 text() layers (fixed: the card sizes its layer pool at compile time). |
| `cal_month_head(x: int, y: int, cw: int, ink: color, sun: color)` | Weekday header of the grid: T2 .. T7, CN over 7 columns of cw px at x, y (7 text() layers). |
| `cal_sheet(x: int, y: int, w: int, h: int, paper: color, ink: color, accent: color)` | Desk-calendar page (tờ lịch) w x h at x, y: header band in accent with "THANG m" ("THANG m/yyyy" from 96 px wide), the day in big dot-matrix digits (3x5 cells), the weekday ("THU SAU", "CHU NHAT") and the lunar date ("AL d/m", " N" in a leap month) in ink on paper. Fits 64 x 64 and up. 3 text() layers. |

## Chi phí (192x64)

Đo bằng `packages/TESTS/run.py` 2026-12-17, runtime cây của host (1 bước = 1 nút cây), 1000 khung 16 ms, trung bình/đỉnh không tính khung 0, gồm cả `clear()` của cảnh (~770 bước) và phần test của cảnh. Trên card `.dpv` đếm rẻ hơn (nhảy lùi, lời gọi, syscall, pixel). `.dpv` = kích thước chương trình VM của cảnh test.

| Cảnh | Đường | Bước/khung TB | Đỉnh | .pdom B | .dpv B |
|---|---|---|---|---|---|
| `calendar-month.dom` | lsb | 32 | 2964 | 11903 | 2468 |
| `calendar-sheet.dom` | lsb | 21 | 24 | 6133 | 1540 |

## Lưu ý

- `cal_tick()` mỗi khung (rẻ: chỉ đọc lại khi `date()` đổi).
- Card xếp lớp fill trước text: `cal_month()` (có fill ô hôm nay) gọi trước `cal_month_head()`; `cal_sheet()` và `cal_month()` không vẽ chung một canvas (cả hai fill rồi text: `.dpv` từ chối fill sau text). Muốn cả hai: hai canvas.
- Chữ trên canvas là ASCII ("THANG", "THU SAU", "AL 3/11"): font canvas 5x7 không có dấu tiếng Việt. Cần dấu: đặt `<text>` lên trên canvas và điền từ `cal_*()`.
- Âm lịch lấy nguyên từ `lunar()` của card (gói không tự đổi lịch). Native giả của run.py trả 3/11 cố định.
- `cal_days/cal_civil` trùng toán với `lumix/format` (lib-found): khi gộp nhánh nên `requires` gói đó.
