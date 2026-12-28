# lumix/countdown 0.1.1

Đếm ngược tới một ngày giờ, tới một giờ trong ngày (lặp mỗi ngày), hoặc một khoảng thời gian. Tối đa 4 bộ đếm (slot). Giờ từ `sys/clock` (`clock()`, `date()`); ngày được đổi thành số ngày bằng phép tính lịch số nguyên nên số ngày còn lại đúng qua tháng, năm nhuận. Khoảng thời gian (`cd_in`) chạy bằng `dt` của `update()`, không cần giờ. Mốc có thể đến từ dữ liệu: `cd_set(s, num(ngay), num(gio))` trong `on("data:…")` (field đẩy về, cache board, hay `sys/net` get).

Chỉ số nguyên / số cố định, không native riêng, tất định (cùng input, cùng seed: cùng khung). Dịch được cả `.pdom` (runtime cây) lẫn `.dpv` (VM của card, `dpvm.py compile`). Native `sys/` gói gọi: 64, 65.

## Ví dụ

```html
<scene size="192x64">
<div id="nen" rect="0,56,192,8"><canvas id="cv"></canvas></div>
<div id="r1" rect="4,20,184,10"><text id="dem">000N 00:00:00</text></div>
</scene>
<script for="cv">
import { cd_date, cd_tick, cd_changed, cd_days, cd_hours, cd_mins, cd_secs, cd_bar } from "lumix/countdown";
let tet = 0;
function init() { tet = cd_date(20270206, 0); }   // slot 0: 00:00 on 2027-02-06
function update(dt: time) {
  cd_tick(dt);
  if (cd_changed(tet)) {
    #dem.text = str(cd_days(tet)) + "N " + pad(cd_hours(tet), 2) + ":" + pad(cd_mins(tet), 2) + ":" + pad(cd_secs(tet), 2);
  }
}
function draw() { cd_bar(0, 2, 192, 4, tet, #00cc44, #202020); }
</script>
```

(Ví dụ trên đã dịch thử qua `prepare.py --pdom 3` và `dpvm.py compile`.) Cảnh test đầy đủ: `packages/TESTS/scenes/countdown-basic.dom`.

## API

| Hàm / hằng | Mô tả |
|---|---|
| `cd_set(s: int, ymd: int, hhmm: int)` | (Re)sets slot s to date ymd (yyyymmdd) at hhmm (e.g. 1830; 0 = midnight). Use it when the target comes from data. |
| `cd_date(ymd: int, hhmm: int): int` | New countdown to date ymd at hhmm. Slot 0..3, -1 when the four are taken. |
| `cd_daily(sec: int): int` | New countdown to second sec of every day (18 * 3600 = 18:00): after it, it counts to the next day's. Slot. |
| `cd_in(ms: int): int` | New countdown of ms milliseconds from now (no clock needed). Slot. |
| `cd_restart(s: int, ms: int)` | Restarts a duration slot with ms milliseconds. |
| `cd_tick(dt: time)` | Advances every slot. Call once per frame from update(dt) (~30 steps a slot, 2 native calls). |
| `cd_left(s: int): int` | Seconds left on slot s, rounded up (0 once reached; -1 while the card has no time or s is not a slot). |
| `cd_left_ms(s: int): int` | Milliseconds left of a duration slot (cd_in), else cd_left(s) * 1000, at most 2147483000 (24.8 days: int32). |
| `cd_days(s: int): int` | Parts of the time left: whole days, hours 0..23, minutes 0..59, seconds 0..59 (0 without time). |
| `cd_hours(s: int): int` | (như trên) |
| `cd_mins(s: int): int` | (như trên) |
| `cd_secs(s: int): int` | (như trên) |
| `cd_done(s: int): bool` | Reached (never for an every-day slot). |
| `cd_just_done(s: int): bool` | Reached at the last cd_tick() (true for one frame: start the confetti here). |
| `cd_changed(s: int): bool` | The seconds left changed at the last cd_tick() (rewrite the text only then). |
| `cd_progress(s: int): int` | Progress 0..1000 since the slot was set (or since the clock came), for a bar. |
| `cd_bar(x: int, y: int, w: int, h: int, s: int, on: color, off: color)` | Progress bar w x h at x, y: done part in on, the rest in off (call from draw()). |

## Chi phí (192x64)

Đo bằng `packages/TESTS/run.py` 2026-12-17, runtime cây của host (1 bước = 1 nút cây), 1000 khung 16 ms, trung bình/đỉnh không tính khung 0, gồm cả `clear()` của cảnh (~770 bước) và phần test của cảnh. Trên card `.dpv` đếm rẻ hơn (nhảy lùi, lời gọi, syscall, pixel). `.dpv` = kích thước chương trình VM của cảnh test.

| Cảnh | Đường | Bước/khung TB | Đỉnh | .pdom B | .dpv B |
|---|---|---|---|---|---|
| `countdown-basic.dom` | lsb | 426 | 749 | 11482 | 4348 |

## Lưu ý

- Chỉ trả số: cảnh tự viết chữ (`str`, `pad`) hoặc vẽ số bằng `lumix/clock`.
- `cd_changed(s)` đúng 1 khung mỗi khi số giây hiển thị đổi: ghi `#text` chỉ lúc đó.
- `cd_just_done(s)` đúng 1 khung lúc về 0 (bắn hiệu ứng, `emit`).
- `params` trong lumix.json là gợi ý cho Studio (khai báo `param` ở cảnh rồi truyền vào `cd_date`).
