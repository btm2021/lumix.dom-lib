# Hoa văn trục in

`bg/s3c-dryprint-rosette@0.1.0`

Họa tiết máy in offset mở qua các bước đối xứng hai bên, giữa màn vẫn tối sạch.

## API và thiết lập

- `setup(w: int,h: int,p: int,ms: int)` cài kích thước, bộ màu và chu kỳ; tối thiểu 64×32.
- `step(dt: time)` nhận thời gian khung, kẹp 0–100 ms.
- `paint()` vẽ trong `draw()` của canvas.
- Canvas đục, đặt trước phần tử chữ. Có thể đặt thông tin lên trên; ảnh mẫu chạy ở 192×64.

- `palette`: Bộ màu, mặc định `0` (từ `0` đến `3`).
- `period`: Chu kỳ (ms), mặc định `9700` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s3c-dryprint-rosette";
function init() { setup(cv.w, cv.h, 0, 9700); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
<div rect="12,20,168,26"><text style="font-family: pixel16; color: #f2e4ca; text-align: center">NHÀ IN</text></div>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/bg-s3c-dryprint-rosette.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
