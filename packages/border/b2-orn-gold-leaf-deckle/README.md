# Mép giấy dát vàng

`border/b2-orn-gold-leaf-deckle@0.1.0`

Các lá vàng vỡ nhỏ khuyết thấp cao khác nhau, phản chiếu từng cụm; mặt giấy bên trong hoàn toàn trống.

## API và bố cục

- `setup(w: int, h: int, palette: int, period: int)`: khởi tạo kích thước, bộ màu và chu kỳ.
- `step(dt: time)`: cập nhật chuyển động với thời gian khung kẹp 0–100 ms.
- `paint()`: gọi trong `draw()` của canvas.

Bộ màu `palette` từ 0 đến 3: gilt-paper, wine-velvet, ivory-sage, lavender-silver. Mặc định 0 (gilt-paper).
Chu kỳ từ 2.800 đến 12.000 ms, mặc định 7.200 ms.

Canvas đục, đặt trước chữ và hình; dải hoạt ảnh tối đa 8 px mỗi cạnh. Kích thước nhỏ nhất 64×32 px.

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-orn-gold-leaf-deckle";
function init() { setup(cv.w, cv.h, 0, 7200); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-orn-gold-leaf-deckle.dom`.
