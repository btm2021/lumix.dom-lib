# Thêu nút nổi

`border/b2-orn-embroidered-dots@0.1.0`

Hai hàng thêu nút có nhịp nhanh chậm khác nhau, giữ chỉ nền mảnh để chữ hiệu rõ.

## API và bố cục

- `setup(w: int, h: int, palette: int, period: int)`: khởi tạo kích thước, bộ màu và chu kỳ.
- `step(dt: time)`: cập nhật chuyển động với thời gian khung kẹp 0–100 ms.
- `paint()`: gọi trong `draw()` của canvas.

Bộ màu `palette` từ 0 đến 3: gilt-paper, wine-velvet, ivory-sage, lavender-silver. Mặc định 2 (ivory-sage).
Chu kỳ từ 2.800 đến 12.000 ms, mặc định 7.000 ms.

Canvas đục, đặt trước chữ và hình; dải hoạt ảnh tối đa 8 px mỗi cạnh. Kích thước nhỏ nhất 64×32 px.

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-orn-embroidered-dots";
function init() { setup(cv.w, cv.h, 2, 7000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-orn-embroidered-dots.dom`.
