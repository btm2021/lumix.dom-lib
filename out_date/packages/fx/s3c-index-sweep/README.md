# Quét mục chỉ dẫn

`fx/s3c-index-sweep@0.1.0`

Dải chỉ mục lộ từng thanh, phân biệt nhịp trái qua phải với hàng bên dưới.

## API và thiết lập

- `setup(w: int,h: int,p: int,ms: int)` cài kích thước, bộ màu và chu kỳ; tối thiểu 64×32.
- `step(dt: time)` nhận thời gian khung, kẹp 0–100 ms.
- `paint()` vẽ trong `draw()` của canvas.
- Canvas đục, đặt trước phần tử chữ. Có thể đặt thông tin lên trên; ảnh mẫu chạy ở 192×64.

- `palette`: Bộ màu, mặc định `2` (từ `0` đến `3`).
- `period`: Chu kỳ (ms), mặc định `9200` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s3c-index-sweep";
function init() { setup(cv.w, cv.h, 2, 9200); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/fx-s3c-index-sweep.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
