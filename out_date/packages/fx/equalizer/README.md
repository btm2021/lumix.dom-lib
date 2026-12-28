# fx/equalizer 0.1.0 · Cột nhạc giữ đỉnh

Mỗi dải có biên độ riêng; vạch màu cam giữ đỉnh rồi rơi chậm hơn thân cột. Dùng như hiệu ứng cho quán nhạc, không lấy tín hiệu âm thanh thực. Chu kỳ điều khiển 32 nhịp mô phỏng liên tiếp; mỗi vòng tiếp tục chuỗi ngẫu nhiên có hạt.

Canvas đục, phần trống màu đen. Đặt canvas trước các lớp chữ hoặc thu nhỏ hộp vẽ theo vùng dành cho hiệu ứng.

## API

- `setup(w: int, h: int, period: int, tintv: int, count: int)`: khởi tạo theo kích thước canvas.
- `step(dt: time)`: nhận thời gian giữa hai khung, giới hạn 0–100 ms.
- `paint()`: chỉ gọi trong `draw()`.
- `period`: chu kỳ 2.200–14.000 ms, mặc định 5.600 ms.
- `enum Tint`: 0 lagoon, 1 honey, 2 orchid, 3 spring. Mặc định 0 (lagoon).
- `count`: Số cột, 6–24, mặc định 20.

## Ví dụ

Chèn vào `<scene>`:

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "fx/equalizer";
function init() { setup(cv.w, cv.h, 5600, 0, 20); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Cảnh thử: `packages/TESTS/scenes/fx-equalizer.dom` (K3, 192×64, seed 7).
Không cần ảnh, font hay mã native. Ngân sách mặc định 3.000 bước VM/khung.
