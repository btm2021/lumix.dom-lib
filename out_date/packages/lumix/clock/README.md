# lumix/clock 0.1.0

Mặt đồng hồ vẽ trên canvas: kim (analog), số 7 đoạn, số chấm kiểu retro (ô 3x5), số lật (flip). Giờ lấy từ `sys/clock` (`clock()`: giây từ 00:00 giờ địa phương, -1 khi card chưa có giờ). `clk_tick(dt)` cộng phần nghìn giây từ đồng hồ khung (mép đổi giây của `clock()` + `dt` của `update()`), nên kim giây quét mượt và số lật có hoạt ảnh. Đồng hồ chữ: cảnh tự ghép `pad(clk_h(), 2)` vào phần tử `<text>`.

Chỉ số nguyên / số cố định, không native riêng, tất định (cùng input, cùng seed: cùng khung). Dịch được cả `.pdom` (runtime cây) lẫn `.dpv` (VM của card, `dpvm.py compile`). Native `sys/` gói gọi: 64.

## Ví dụ

```html
<scene size="192x64">
<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { clk_tick, clk_h, clk_m, clk_blink, clk_analog, clk_seg2, clk_colon } from "lumix/clock";
function update(dt: time) { clk_tick(dt); }
function draw() {
  clear(#000000);
  clk_analog(32, 32, 30, true, #808080, #ffffff, #ff3030);   // analog face, sweeping second hand
  clk_seg2(72, 12, clk_h(), 22, 40, 4, 6, #00ff80);           // HH in 7 segments
  if (clk_blink()) { clk_colon(124, 12, 4, 40, #00ff80); }
  clk_seg2(136, 12, clk_m(), 22, 40, 4, 6, #00ff80);          // MM
}
</script>
```

(Ví dụ trên đã dịch thử qua `prepare.py --pdom 3` và `dpvm.py compile`.) Cảnh test đầy đủ: `packages/TESTS/scenes/clock-analog.dom`, `packages/TESTS/scenes/clock-digits.dom`, `packages/TESTS/scenes/clock-retro.dom`, `packages/TESTS/scenes/clock-flip.dom`.

## API

| Hàm / hằng | Mô tả |
|---|---|
| `clk_tick(dt: time)` | Reads the card clock. Call once per frame from update(dt) (1 native call, ~25 steps). |
| `clk_ok(): bool` | The card has the time. |
| `clk_changed(): bool` | The shown second changed at the last clk_tick() (rewrite texts only then). |
| `clk_sec(): int` | Seconds since 00:00 (-1 without time). |
| `clk_prev(): int` | The value of clk_sec() before the last change (old digits of a flip). |
| `clk_h(): int` | Hour 0..23, minute, second (0 without time). |
| `clk_m(): int` | (như trên) |
| `clk_s(): int` | (như trên) |
| `clk_ms(): int` | Milliseconds into the current second, 0..999. |
| `clk_h12(): int` | Hour on a 12-hour dial (0 -> 12) and afternoon flag. |
| `clk_pm(): bool` | (như trên) |
| `clk_blink(): bool` | Colon blink: on in the first half of each second (always on until the first edge). |
| `clk_flip_p(dur: int): int` | Flip phase 0..1000 over dur ms after the last change (1000 = settled). |
| `clk_digit(v: int, k: int): int` | Digit k of seconds-of-day value v: 0 hour tens, 1 hour units, 2 minute tens, 3 minute units, 4/5 seconds. |
| `clk_seg(x: int, y: int, d: int, w: int, h: int, t: int, c: color)` | 7-segment digit d (0..9, other: dash) in a w x h box at x, y, stroke t px. ~40 steps. |
| `clk_seg2(x: int, y: int, v: int, w: int, h: int, t: int, gap: int, c: color)` | Two 7-segment digits of v (00..99) with gap px between them. |
| `clk_flip_v(x: int, y: int, w: int, h: int, pair: int, p: int, c: color, card: color)` | Flip digit: a card w x h in colour card, digit colour c, stroke max(1, w / 5). pair = old * 10 + new digit; p = phase 0..1000 (clk_flip_p()). First half: the old top half folds down; second half: the new bottom half unfolds. For any digits (countdowns, scores); clk_flip() is the clock's own. |
| `clk_flip(x: int, y: int, w: int, h: int, k: int, dur: int, c: color, card: color)` | Flip digit k (clk_digit order) of the clock, flipping over dur ms after each change. |
| `clk_dot(x: int, y: int, d: int, s: int, g: int, c: color)` | Retro dot-matrix digit: 3x5 cells of s px, each lit cell a (s - g) square (g = gap, 0..s-1). Size 3s x 5s. |
| `clk_dot2(x: int, y: int, v: int, s: int, g: int, c: color)` | Two dot-matrix digits of v (00..99), s px cells, gap g, one cell between digits. |
| `clk_colon(x: int, y: int, s: int, h: int, c: color)` | Colon of two s x s squares, centred in height h at x, y (draw it only when clk_blink() for a blinking one). |
| `clk_line(x0: int, y0: int, x1: int, y1: int, c: color)` | Line from x0, y0 to x1, y1 (8.8 fixed-point steps, one pixel() per point; ~12 steps per point). |
| `clk_analog(cx: int, cy: int, r: int, secs: bool, mark: color, hand: color, sc: color)` | Analog dial of radius r at cx, cy: 12 marks (3, 6, 9, 12 as 2x2), hour and minute hands, a sweeping second hand (secs: false hides it). Colours: marks, hands, second hand. ~600-1100 steps at r = 30 (one pixel per point). |

## Chi phí (192x64)

Đo bằng `packages/TESTS/run.py` 2026-12-17, runtime cây của host (1 bước = 1 nút cây), 1000 khung 16 ms, trung bình/đỉnh không tính khung 0, gồm cả `clear()` của cảnh (~770 bước) và phần test của cảnh. Trên card `.dpv` đếm rẻ hơn (nhảy lùi, lời gọi, syscall, pixel). `.dpv` = kích thước chương trình VM của cảnh test.

| Cảnh | Đường | Bước/khung TB | Đỉnh | .pdom B | .dpv B |
|---|---|---|---|---|---|
| `clock-analog.dom` | lsb | 2221 | 2509 | 8991 | 2028 |
| `clock-digits.dom` | lsb | 101 | 1578 | 8798 | 2860 |
| `clock-retro.dom` | lsb | 128 | 2460 | 4996 | 2260 |
| `clock-flip.dom` | lsb | 1080 | 2673 | 10583 | 10268 |

## Lưu ý

- Gọi `clk_tick(dt)` mỗi khung trong `update()`. Biến toàn cục chỉ được ghi khi giá trị đổi, nên `draw()` chỉ chạy lại khi mặt đồng hồ thật sự đổi (đồng hồ số: 1 lần/giây; đồng hồ kim có kim giây: mỗi khung).
- Màu là hằng viết ở lời gọi trong `draw()` (canvas của card là bộ đệm màu chỉ số). Một biểu thức `?:` làm đối số màu bị `.dpv` từ chối: dùng `if` (xem báo cáo).
- `clk_flip(…)` vẽ nhiều: ~1300-1500 bước/chữ số trong lúc lật trên host; ô canvas 40x32 cho 2 chữ số là vừa ngân sách 3000.
- Thứ tự lớp trên card: mọi `fill`/`pixel` trước `text`. Các hàm của gói chỉ dùng `fill`.
