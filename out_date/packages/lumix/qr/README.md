# lumix/qr 0.2.0

Đời sống của mã QR. Mã là `<qr action= value= option=>` của trình dịch (nướng thành hình chữ nhật lúc dịch; cú pháp, bảng action, option, 3 luật quét: docs 08 mục 7b của lumix.css-framework). Gói có hai phần:

1. **Dùng tự động** (0.2.0): `option` có `anim` (pulse, chase, wave, sparkle, scan), `frame.style: chase` hoặc `anim.onscan` (burst, flash) thì trình dịch tự thêm một script cảnh import gói này, mỗi khung đổi màu các phần của mã: `#<id>_f0..f2` (3 góc định vị), `#<id>_d0..d3` (4 dải hàng của phần còn lại), `#<id>_fr0..fr7` (8 đoạn khung, theo chiều kim đồng hồ từ góc trên trái). Mỗi lượt hiệu ứng có `anim.still` ms (≥ 800) mã đứng yên đúng màu để quét; khung luôn nằm ngoài viền yên tĩnh. Quét xong: `qr_scanned()`, hôm nay qua lệnh `command:qr_scan` (sự kiện `qr:scan` khi card có).
2. **Tự vẽ** (từ 0.1.0): canvas đặt SAU mã vẽ ngoặc góc thở, đèn chạy, loé khi quét (`qr_frame`, `qr_chase`, `qr_burst`); số cho phần tử bên trên (vạch quét `qr_scan_y`, nhãn nhấp nháy `qr_alpha`).

Script của cảnh cũng tự đổi màu được các phần trên (`#qr_d1.color = …`; `#qr.color` là màu sáng). Chỉ số nguyên / số cố định, không native riêng, tất định.

## Ví dụ

```html
<scene size="192x64">
<div id="a" rect="0,0,64,64"><qr id="qa" option="chase" /></div>
<div id="b" rect="64,0,64,64"><qr id="qb" action="text" value="LUMIX"
  option='{"preset": "pulse", "anim": {"style": "wave", "onscan": "flash", "speed": 900, "still": 1500}}' /></div>
</scene>
```

Không cần `<script>`: trình dịch thêm script gói. Tự dùng gói (canvas sau mã):

```html
<scene size="192x64">
<div id="nen" rect="0,0,80,64"><canvas id="cv"></canvas></div>
<div id="ma" rect="12,4,56,56"><qr id="qr" action="text" value="HTTPS://LUMIX.VN" /></div>
</scene>
<script for="cv">
import { qr_scanned, qr_tick, qr_frame, qr_chase, qr_burst } from "lumix/qr";
on("command:scanned", () => { qr_scanned(); });
function update(dt: time) { qr_tick(dt); }
function draw() {
  clear(#000000);
  qr_frame(12, 4, 56, 1, #00c0ff, #ffff00);
  qr_chase(12, 4, 56, 1, 4, #ffffff);
  qr_burst(12, 4, 56, #ffcc00);
}
</script>
```

Cảnh test: `packages/TESTS/scenes/qr-anim.dom` (tự động), `qr-styled.dom` (canvas).

## API

| Hàm / hằng | Mô tả |
|---|---|
| `enum Qs { idle, scanned }` | States. |
| `qr_hold(ms: int)` | Ms the scanned state lasts before idle again (default 4000). |
| `qr_scanned()` | The code was scanned: burst, flash, then idle after qr_hold ms. |
| `qr_reset()` | Back to idle now. |
| `qr_tick(dt: time)` | Advances the animation. Call from update(dt). |
| `qr_state(): int` | State now (int of Qs), scans counted, ms in the scanned state. |
| `qr_count(): int` | (như trên) |
| `qr_ms(): int` | (như trên) |
| `qr_just(): bool` | True for the frame the scanned state began. |
| `qr_alpha(): int` | Alpha 60..255 of a label that pulses every 1.6 s ("QUÉT MÃ"): #label.alpha = qr_alpha(). Solid while scanned. |
| `qr_scan_y(h: int): int` | Row 0..h-1 of a scan line sweeping down over a code h px tall every 2 s: #line.y = top + qr_scan_y(h). |
| `qr_frame(x: int, y: int, s: int, gap: int, c: color, c2: color)` | Corner brackets around the square code at x, y (size s), gap px away plus a 0..2 px breath; arm length s / 4, 2 px thick. Colour c, or c2 blinking while scanned. Call from draw() (8 fills). |
| `qr_chase(x: int, y: int, s: int, gap: int, n: int, c: color)` | n lights (1..8) chasing round the code at x, y size s, gap px out, one lap every 3 s; 2 x 2 dots in c. |
| `qr_burst(x: int, y: int, s: int, c: color)` | While scanned (first 1.5 s): 12 sparks fly out from the code's centre edge at x, y size s; c. |
| `qr_col(a: color, b: color, k: int): color` | Colour between a (k = 0) and b (k = 255). |
| `qr_k(style: int, i: int, n: int, speed: int, still: int): int` | Mix 0..255 of part i of n for anim style (1 pulse, 2 chase, 3 wave, 4 sparkle, 5 scan): each cycle is speed ms of effect then still ms at 0 (the code in its own colours, scannable). |
| `qr_run(i: int, n: int): int` | Mix 0..255 of part i of n of a running frame: one lap every 1.6 s, a bright part and a dim tail. |
| `qr_hit(mode: int, i: int, n: int): int` | Mix 0..255 of part i of n in the first 1.5 s after a scan: mode 1 flash (all blink), 2 burst (a light runs round). |


## Chi phí (192x64)

Đo bằng `packages/TESTS/run.py` 2026-12-18 trên `dpv_play` (VM của card), 1000 khung 16 ms.

| Cảnh | Bước/khung đỉnh | .pdp B | .dpv B |
|---|---|---|---|
| `qr-anim.dom` (3 mã: chase + khung chạy, wave + flash, sparkle + khung chấm + burst) | 44 | 71904 | 6460 |
| `qr-styled.dom` (canvas: ngoặc, đèn chạy, burst, vạch quét) | 395 | 14832 | 2316 |

## Lưu ý

- Mã đổi lúc chạy (theo phiên, theo giao dịch) cần `sys/qr` (chưa có trong flux 1.7.4). Mã qua server (`page`, `link`, `vote`…) là URL cố định của mã khách đăng ký: nội dung đổi ở server, không cần dịch lại.
- `color.gradient` không đi cùng `anim` (mỗi phần đổi màu cần một màu).
- Phần tử nhóm (`<div>`) không được lái `alpha`/`visible` từ script trên `.dpv`: lái phần tử lá.
