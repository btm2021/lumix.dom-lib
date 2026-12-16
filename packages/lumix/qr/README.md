# lumix/qr 0.1.0

Hiệu ứng quanh mã QR. Mã là `<qr value="…">` tĩnh của trình dịch (nướng thành hình chữ nhật lúc dịch, màu bằng CSS: docs 08 mục 7b); gói vẽ trên canvas đặt SAU mã (canvas đục, phần tử QR đứng sau trong cảnh nên nằm trên): ngoặc góc thở, đèn chạy quanh mã, loé lên khi được quét; và số cho phần tử bên trên (vạch quét, nhãn "QUÉT MÃ" nhấp nháy). Trạng thái: idle, scanned (`qr_scanned()`: hôm nay từ `on("command:…")`).

Chỉ số nguyên / số cố định, không native riêng, tất định (cùng input, cùng seed: cùng khung). Dịch được cả `.pdom` (runtime cây) lẫn `.dpv` (VM của card, `dpvm.py compile`).

## Ví dụ

```html
<scene size="192x64">
<div id="nen" rect="0,0,80,64"><canvas id="cv"></canvas></div>
<div id="ma" rect="12,4,56,56"><qr id="qr" value="HTTPS://LUMIX.VN" style="color: #000000; background: #ffffff" /></div>
<div id="line" rect="12,4,56,1" style="background: #ff2020"></div>
</scene>
<script for="cv">
import { qr_scanned, qr_tick, qr_scan_y, qr_frame, qr_chase, qr_burst } from "lumix/qr";
on("command:scanned", () => { qr_scanned(); });
function update(dt: time) { qr_tick(dt); #line.y = 4 + qr_scan_y(56); }
function draw() {
  clear(#000000);
  qr_frame(12, 4, 56, 1, #00c0ff, #ffff00);
  qr_chase(12, 4, 56, 1, 4, #ffffff);
  qr_burst(12, 4, 56, #ffcc00);
}
</script>
```

(Ví dụ trên đã dịch thử qua `prepare.py --pdom 3` và `dpvm.py compile`.) Cảnh test đầy đủ: `packages/TESTS/scenes/qr-styled.dom`.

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

## Chi phí (192x64)

Đo bằng `packages/TESTS/run.py` 2026-12-17, runtime cây của host (1 bước = 1 nút cây), 1000 khung 16 ms, trung bình/đỉnh không tính khung 0, gồm cả `clear()` của cảnh (~770 bước) và phần test của cảnh. Trên card `.dpv` đếm rẻ hơn (nhảy lùi, lời gọi, syscall, pixel). `.dpv` = kích thước chương trình VM của cảnh test.

| Cảnh | Đường | Bước/khung TB | Đỉnh | .pdom B | .dpv B |
|---|---|---|---|---|---|
| `qr-styled.dom` | pdom | 916 | 1217 | 15614 | 2316 |

## Lưu ý

- QR đổi lúc chạy (mã theo phiên, theo giao dịch) cần `sys/qr` (chưa có trong flux 1.7.4). Đề xuất: `sys/qr.set(slot, chuỗi)` dựng ma trận trên card vào một phần tử `<qr>` có sẵn, và sự kiện `qr.scanned` từ cloud.
- Phần tử nhóm (`<div>`) không được lái `alpha`/`visible` từ script trên `.dpv`: lái phần tử lá (`#nhan.alpha`).
