# Viền chân cột cẩm thạch

`border/s3c-marble-capitals@0.1.0`

Bậc đầu cột cẩm thạch thay đổi nhịp hai hàng nhưng giữ bốn cạnh rõ.

## API và thiết lập

- `setup(w: int,h: int,p: int,ms: int)` cài kích thước, bộ màu và chu kỳ; tối thiểu 64×32.
- `step(dt: time)` nhận thời gian khung, kẹp 0–100 ms.
- `paint()` vẽ trong `draw()` của canvas.
- Canvas đục, đặt trước phần tử chữ. Viền giới hạn dải 8 px, vùng giữa không xuất điểm sáng.

- `palette`: Bộ màu, mặc định `0` (từ `0` đến `3`).
- `period`: Chu kỳ (ms), mặc định `8100` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/s3c-marble-capitals";
function init() { setup(cv.w, cv.h, 0, 8100); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/border-s3c-marble-capitals.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
