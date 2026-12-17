# Con dấu nối nhịp

`fx/s3c-ink-stamp-chain@0.1.0`

Con dấu nối tiếp nhau, dấu mới nhất sáng nhấn, dấu cũ giữ viền mỏng.

## API và thiết lập

- `setup(w: int,h: int,p: int,ms: int)` cài kích thước, bộ màu và chu kỳ; tối thiểu 64×32.
- `step(dt: time)` nhận thời gian khung, kẹp 0–100 ms.
- `paint()` vẽ trong `draw()` của canvas.
- Canvas đục, đặt trước phần tử chữ. Có thể đặt thông tin lên trên; ảnh mẫu chạy ở 192×64.

- `palette`: Bộ màu, mặc định `1` (từ `0` đến `3`).
- `period`: Chu kỳ (ms), mặc định `9700` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s3c-ink-stamp-chain";
function init() { setup(cv.w, cv.h, 1, 9700); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/fx-s3c-ink-stamp-chain.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
