# Chuỗi ngọc trai

`border/b2-orn-pearl-string@0.1.0`

Chấm ngọc cỡ không đều rủ khỏi dây mảnh. Ánh điểm dịch tuần tự, không đổi trắng toàn viền.

## API và bố cục

- `setup(w: int, h: int, palette: int, period: int)`: khởi tạo kích thước, bộ màu và chu kỳ.
- `step(dt: time)`: cập nhật chuyển động với thời gian khung kẹp 0–100 ms.
- `paint()`: gọi trong `draw()` của canvas.

Bộ màu `palette` từ 0 đến 3: gilt-paper, wine-velvet, ivory-sage, lavender-silver. Mặc định 2 (ivory-sage).
Chu kỳ từ 2.800 đến 12.000 ms, mặc định 8.400 ms.

Canvas đục, đặt trước chữ và hình; dải hoạt ảnh tối đa 8 px mỗi cạnh. Kích thước nhỏ nhất 64×32 px.

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-orn-pearl-string";
function init() { setup(cv.w, cv.h, 2, 8400); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-orn-pearl-string.dom`.
