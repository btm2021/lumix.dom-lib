# fx/loading-dots 0.1.0 · Ba chấm chờ

Ba bóng nảy luân phiên; bóng đổ biến hẹp khi chấm lên cao. Thích hợp cho trạng thái chờ ngắn, không biểu thị phần trăm đã tải.

Canvas đục, phần trống màu đen. Đặt canvas trước các lớp chữ hoặc thu nhỏ hộp vẽ theo vùng dành cho hiệu ứng.

## API

- `setup(w: int, h: int, period: int, tintv: int)`: khởi tạo theo kích thước canvas.
- `step(dt: time)`: nhận thời gian giữa hai khung, giới hạn 0–100 ms.
- `paint()`: chỉ gọi trong `draw()`.
- `period`: chu kỳ 2.200–14.000 ms, mặc định 3.450 ms.
- `enum Tint`: 0 lagoon, 1 honey, 2 orchid, 3 spring. Mặc định 2 (orchid).

## Ví dụ

Chèn vào `<scene>`:

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "fx/loading-dots";
function init() { setup(cv.w, cv.h, 3450, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Cảnh thử: `packages/TESTS/scenes/fx-loading-dots.dom` (K3, 192×64, seed 7).
Không cần ảnh, font hay mã native. Ngân sách mặc định 3.000 bước VM/khung.
