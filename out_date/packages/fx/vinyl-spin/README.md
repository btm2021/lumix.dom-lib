# fx/vinyl-spin 0.1.0 · Đĩa than

Hai cung phản sáng và chấm đánh dấu quay quanh nhãn đĩa. Tay cần ở bên phải cố định để người xem nhận ra chiều xoay. Dùng cho góc nhạc hoặc quán cà phê.

Canvas đục, phần trống màu đen. Đặt canvas trước các lớp chữ hoặc thu nhỏ hộp vẽ theo vùng dành cho hiệu ứng.

## API

- `setup(w: int, h: int, period: int, tintv: int)`: khởi tạo theo kích thước canvas.
- `step(dt: time)`: nhận thời gian giữa hai khung, giới hạn 0–100 ms.
- `paint()`: chỉ gọi trong `draw()`.
- `period`: chu kỳ 2.200–14.000 ms, mặc định 6.500 ms.
- `enum Tint`: 0 lagoon, 1 honey, 2 orchid, 3 spring. Mặc định 2 (orchid).

## Ví dụ

Chèn vào `<scene>`:

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "fx/vinyl-spin";
function init() { setup(cv.w, cv.h, 6500, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Cảnh thử: `packages/TESTS/scenes/fx-vinyl-spin.dom` (K3, 192×64, seed 7).
Không cần ảnh, font hay mã native. Ngân sách mặc định 3.000 bước VM/khung.
