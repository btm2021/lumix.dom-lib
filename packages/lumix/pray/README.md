# lumix/pray 0.1.0

Giờ cầu nguyện Hồi giáo. Tính ngay trên card từ vĩ độ, kinh độ, múi giờ (vị trí mặt trời theo số ngày, số cố định Q16.16 trên bảng sin/cos của lõi, hàm ngược bằng chia đôi; các cách tính MWL, ISNA, Egypt, Makkah, Karachi, JAKIM/Kemenag/MUIS), hoặc đặt từ thời khoá biểu (dữ liệu, param). Sau đó: giờ kế tiếp, số giây còn lại, giờ đang ở, mép 1 khung lúc vào giờ (adhan), tên giờ bằng 4 thứ tiếng (en, ms, vi, tr; ASCII).

Chỉ số nguyên / số cố định, không native riêng, tất định (cùng input, cùng seed: cùng khung). Dịch được cả `.pdom` (runtime cây) lẫn `.dpv` (VM của card, `dpvm.py compile`). Native `sys/` gói gọi: 64, 65.

## Ví dụ

```html
<scene size="192x64">
<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div id="r1" rect="100,4,90,10"><text id="gio">00:00</text></div>
</scene>
<script for="cv">
import { Method, Lang, pr_setup, pr_tick, pr_ready, pr_next, pr_h, pr_m, pr_just, pr_name } from "lumix/pray";
let k = -1;
function init() { pr_setup(31390, 1016869, 480, Method.jakim, 1); }   // Kuala Lumpur, UTC+8
function update(dt: time) {
  pr_tick();                                   // recomputes once a day, one time per frame
  if (pr_ready() && pr_next() != k) { k = pr_next(); #gio.text = pad(pr_h(k), 2) + ":" + pad(pr_m(k), 2); }
  if (pr_just()) { emit("adhan", k); }
}
function draw() { clear(#000000); pr_name(4, 4, k, Lang.ms, #ffcc00); }
</script>
```

(Ví dụ trên đã dịch thử qua `prepare.py --pdom 3` và `dpvm.py compile`.) Cảnh test đầy đủ: `packages/TESTS/scenes/pray-times.dom`.

## API

| Hàm / hằng | Mô tả |
|---|---|
| `enum Pr { fajr, sunrise, dhuhr, asr, maghrib, isha }` | The six times of a day; functions take their int: pr_time(int(Pr.asr)) or pr_time(3). |
| `enum Method { mwl, isna, egypt, makkah, karachi, jakim }` | Calculation methods (Fajr / Isha sun angles): mwl 18 / 17, isna 15 / 15, egypt 19.5 / 17.5, makkah 18.5 / Isha 90 min after Maghrib, karachi 18 / 18, jakim 20 / 18 (Malaysia, Indonesia, Singapore). |
| `enum Lang { en, ms, vi, tr }` | Languages of pr_name(): English, Malay / Indonesian, Vietnamese (without marks: canvas font), Turkish (no marks). |
| `pr_setup(lat_e4: int, lon_e4: int, tz: int, method: Method, asr_factor: int)` | Computes the times on the card: lat_e4, lon_e4 in 1/10000 degree (Hà Nội 21.0285, 105.8542 -> 210285, 1058542), tz in minutes east of UTC (Việt Nam 420), method (Method), asr_factor 1 (Shafi'i) or 2 (Hanafi). Recomputed each new day by pr_tick(), one item per frame (~300-700 steps each on the host tree). |
| `pr_calc_day(ymd: int)` | Computes every time of day ymd at once (init(), or a test: ~2500 steps). |
| `pr_set(i: int, minutes: int)` | Sets time i (0..5, Pr order) to minutes since 00:00 (a timetable from data or a param; stops the computation). |
| `pr_adjust(i: int, minutes: int)` | Minutes added to time i (both computed and set times; the usual ihtiyat is 1..3). |
| `pr_tick()` | Reads the clock, computes a new day's times (one item per frame), finds the next prayer. Call from update(). |
| `pr_ready(): bool` | All six times are known (computed or set). |
| `pr_time(i: int): int` | Minutes since 00:00 of time i (-1 unknown), and its hour / minute. |
| `pr_h(i: int): int` | (như trên) |
| `pr_m(i: int): int` | (như trên) |
| `pr_next(): int` | The next prayer (sunrise skipped; after Isha: Fajr), as an int of Pr; -1 unknown. |
| `pr_left(): int` | Seconds to the next prayer (-1 unknown). |
| `pr_current(): int` | The prayer whose time it is now (-1 before Fajr). |
| `pr_just(): bool` | A prayer time began at the last pr_tick() (one frame: start the adhan screen). |
| `pr_name(x: int, y: int, i: int, lang: Lang, c: color)` | Name of time i in language lang at x, y in colour c (one text() layer; call from draw()). |

## Chi phí (192x64)

Đo bằng `packages/TESTS/run.py` 2026-12-17, runtime cây của host (1 bước = 1 nút cây), 1000 khung 16 ms, trung bình/đỉnh không tính khung 0, gồm cả `clear()` của cảnh (~770 bước) và phần test của cảnh. Trên card `.dpv` đếm rẻ hơn (nhảy lùi, lời gọi, syscall, pixel). `.dpv` = kích thước chương trình VM của cảnh test.

| Cảnh | Đường | Bước/khung TB | Đỉnh | .pdom B | .dpv B |
|---|---|---|---|---|---|
| `pray-times.dom` | lsb | 69 | 2136 | 20686 | 5240 |

## Lưu ý

- Kiểm bằng cùng công thức dấu phẩy động (kiểu PrayTimes.org) ở 3 nơi: Hà Nội 2026-12-11 MWL, Kuala Lumpur 2026-06-21 JAKIM, Makkah 2026-03-20 (lệch ≤ 1 phút). Chưa đối chiếu thời khoá biểu chính thức: nơi có bảng chính thức thì đặt bằng `pr_set`/`pr_adjust`.
- `pr_tick()` mỗi khung: sang ngày mới thì tính lại, mỗi khung một giờ (6 khung), nên không khung nào vượt ngân sách. `pr_calc_day(ymd)` tính cả 6 giờ một lần (~2100 bước, dùng trong `init()`).
- Giờ là phút từ 00:00 giờ địa phương; sunrise chỉ để hiển thị, `pr_next` bỏ qua nó.
- Vùng vĩ độ cao (> 48°) chưa có luật đêm ngắn: isha/fajr có thể -1.
