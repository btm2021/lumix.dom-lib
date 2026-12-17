# fx/kite-tail 0.1.0 · Diều giấy

Con diều ghép bốn mảng màu đón gió; đuôi lượn theo đường cong có các nơ nhỏ. Dùng trong cảnh mùa hè, hội chợ hoặc cửa hàng đồ chơi.

Canvas đục, phần trống màu đen. Đặt canvas trước các lớp chữ hoặc thu nhỏ hộp vẽ theo vùng dành cho hiệu ứng.

## API

- `setup(w: int, h: int, period: int, tintv: int)`: khởi tạo theo kích thước canvas.
- `step(dt: time)`: nhận thời gian giữa hai khung, giới hạn 0–100 ms.
- `paint()`: chỉ gọi trong `draw()`.
- `period`: chu kỳ 2.200–14.000 ms, mặc định 9.400 ms.
- `enum Tint`: 0 lagoon, 1 honey, 2 orchid, 3 spring. Mặc định 1 (honey).

## Ví dụ

Chèn vào `<scene>`:

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "fx/kite-tail";
function init() { setup(cv.w, cv.h, 9400, 1); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Cảnh thử: `packages/TESTS/scenes/fx-kite-tail.dom` (K3, 192×64, seed 7).
Không cần ảnh, font hay mã native. Ngân sách mặc định 3.000 bước VM/khung.
