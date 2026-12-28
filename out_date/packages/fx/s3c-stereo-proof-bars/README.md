# Thanh soát lớp kép

`fx/s3c-stereo-proof-bars@0.1.0`

Hai lượt in dịch đối pha, khoảng canh mực ở giữa vẫn để trống.

## API và thiết lập

- `setup(w: int,h: int,p: int,ms: int)` cài kích thước, bộ màu và chu kỳ; tối thiểu 64×32.
- `step(dt: time)` nhận thời gian khung, kẹp 0–100 ms.
- `paint()` vẽ trong `draw()` của canvas.
- Canvas đục, đặt trước phần tử chữ. Có thể đặt thông tin lên trên; ảnh mẫu chạy ở 192×64.

- `palette`: Bộ màu, mặc định `0` (từ `0` đến `3`).
- `period`: Chu kỳ (ms), mặc định `8700` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s3c-stereo-proof-bars";
function init() { setup(cv.w, cv.h, 0, 8700); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/fx-s3c-stereo-proof-bars.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
