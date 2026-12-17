# Viền dấu sáp góc

`border/s3c-wax-seal-corners@0.1.0`

Dấu sáp giữ nguyên bốn góc, bậc sáng mở rộng ra ngoài, không phủ giữa khung.

## API và thiết lập

- `setup(w: int,h: int,p: int,ms: int)` cài kích thước, bộ màu và chu kỳ; tối thiểu 64×32.
- `step(dt: time)` nhận thời gian khung, kẹp 0–100 ms.
- `paint()` vẽ trong `draw()` của canvas.
- Canvas đục, đặt trước phần tử chữ. Viền giới hạn dải 8 px, vùng giữa không xuất điểm sáng.

- `palette`: Bộ màu, mặc định `1` (từ `0` đến `3`).
- `period`: Chu kỳ (ms), mặc định `9100` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/s3c-wax-seal-corners";
function init() { setup(cv.w, cv.h, 1, 9100); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/border-s3c-wax-seal-corners.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
