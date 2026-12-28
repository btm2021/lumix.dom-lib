# Khoang bản vẽ

`bg/s3c-blueprint-bay@0.1.0`

Nền bản vẽ chia khoang, dấu kiểm đi từng ô thay vì chạy toàn màn.

## API và thiết lập

- `setup(w: int,h: int,p: int,ms: int)` cài kích thước, bộ màu và chu kỳ; tối thiểu 64×32.
- `step(dt: time)` nhận thời gian khung, kẹp 0–100 ms.
- `paint()` vẽ trong `draw()` của canvas.
- Canvas đục, đặt trước phần tử chữ. Có thể đặt thông tin lên trên; ảnh mẫu chạy ở 192×64.

- `palette`: Bộ màu, mặc định `2` (từ `0` đến `3`).
- `period`: Chu kỳ (ms), mặc định `8700` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s3c-blueprint-bay";
function init() { setup(cv.w, cv.h, 2, 8700); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
<div rect="12,20,168,26"><text style="font-family: pixel16; color: #f2e4ca; text-align: center">NHÀ IN</text></div>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/bg-s3c-blueprint-bay.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
