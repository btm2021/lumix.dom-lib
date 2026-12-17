# fx/arrow-flow 0.1.0 · Dẫn lối

Các mũi tên trượt nối đuôi trên trục ngang; điểm sáng chạy qua cả dãy. Đổi hướng theo phía lối vào. Tránh đặt lớp chữ che mũi tên khi dùng chỉ đường.

Canvas đục, phần trống màu đen. Đặt canvas trước các lớp chữ hoặc thu nhỏ hộp vẽ theo vùng dành cho hiệu ứng.

## API

- `setup(w: int, h: int, period: int, tintv: int, direction: int)`: khởi tạo theo kích thước canvas.
- `step(dt: time)`: nhận thời gian giữa hai khung, giới hạn 0–100 ms.
- `paint()`: chỉ gọi trong `draw()`.
- `period`: chu kỳ 2.200–14.000 ms, mặc định 4.500 ms.
- `enum Tint`: 0 lagoon, 1 honey, 2 orchid, 3 spring. Mặc định 1 (honey).
- `direction`: Hướng chạy (0 phải, 1 trái), 0–1, mặc định 0.

## Ví dụ

Chèn vào `<scene>`:

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "fx/arrow-flow";
function init() { setup(cv.w, cv.h, 4500, 1, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Cảnh thử: `packages/TESTS/scenes/fx-arrow-flow.dom` (K3, 192×64, seed 7).
Không cần ảnh, font hay mã native. Ngân sách mặc định 3.000 bước VM/khung.
