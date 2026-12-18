# Mặt số quả lắc chẵn lẻ

`clock/face-parity-pendulum@0.1.0`. Họ mặt số: Lai analog. Quả lắc ngắn đổi trái phải theo giây chẵn lẻ; ba kim vẫn biểu diễn góc giờ.

## Dùng mặt đồng hồ

- Canvas vuông 64×64 (cảnh thử 192×64). Bố cục ngang cũng đặt mặt số ở giữa canvas, bán kính tính theo chiều ngắn.
- `face_parity_pendulum_face_setup(w: int, h: int)` khởi tạo. `face_parity_pendulum_face_tick()` đọc giờ địa phương thiết bị qua `sys/util`; chỉ vẽ lại khi giây đổi. `face_parity_pendulum_face_paint()` gọi từ `draw()` của canvas.
- `face_parity_pendulum_face_sample(s: int)` cấp giờ bằng số giây trong ngày cho kiểm thử, `-1` trả về nguồn thiết bị. Cảnh sản phẩm không gọi hàm này.
- Tích hợp host chỉ nhận chữ: `face_parity_pendulum_setup(e: el)` và `face_parity_pendulum_tick()` hiện HH:MM:SS, không tạo canvas. Scene dưới đây là cách nhúng mặt số; trường `register.canvas` mô tả API, không khẳng định Store hiện tự dựng canvas.
- Không có giờ thì bỏ kim; ảnh xem trước chính thức do runtime Lumix dựng với giờ mô phỏng. Chưa xác nhận phần cứng RTC/NTP ngoài thiết bị.

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #130e1d"></div>
<div rect="9,16,46,2" style="background: #ab8bbc"></div>
<div rect="7,23,50,14"><text style="font-family: pixel8; text-align: center; color: #f0e0f4">TICK</text></div>
<div rect="136,45,48,2" style="background: #e18bbc"></div>
<div rect="136,19,48,16"><text style="font-family: pixel8; text-align: center; color: #ab8bbc">TOCK</text></div>
<div rect="64,0,64,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { face_parity_pendulum_face_setup, face_parity_pendulum_face_tick, face_parity_pendulum_face_paint } from "clock/face-parity-pendulum";
function init() { face_parity_pendulum_face_setup(cv.w,cv.h); }
function update(dt: time) { face_parity_pendulum_face_tick(); }
function draw() { face_parity_pendulum_face_paint(); }
</script>
</scene>
```

Cảnh thử: `packages/TESTS/scenes/clock-face-parity-pendulum.dom`.
