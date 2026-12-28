# Mặt số ô cửa bản vẽ

`clock/face-blueprint-window@0.1.0`. Họ mặt số: Hình học và kiến trúc. Góc bản vẽ có hai nhánh vuông và một đường chéo, mặt số phía trong.

## Dùng mặt đồng hồ

- Canvas vuông 64×64 (cảnh thử 192×64). Bố cục ngang cũng đặt mặt số ở giữa canvas, bán kính tính theo chiều ngắn.
- `face_blueprint_window_face_setup(w: int, h: int)` khởi tạo. `face_blueprint_window_face_tick()` đọc giờ địa phương thiết bị qua `sys/util`; chỉ vẽ lại khi giây đổi. `face_blueprint_window_face_paint()` gọi từ `draw()` của canvas.
- `face_blueprint_window_face_sample(s: int)` cấp giờ bằng số giây trong ngày cho kiểm thử, `-1` trả về nguồn thiết bị. Cảnh sản phẩm không gọi hàm này.
- Tích hợp host chỉ nhận chữ: `face_blueprint_window_setup(e: el)` và `face_blueprint_window_tick()` hiện HH:MM:SS, không tạo canvas. Scene dưới đây là cách nhúng mặt số; trường `register.canvas` mô tả API, không khẳng định Store hiện tự dựng canvas.
- Không có giờ thì bỏ kim; ảnh xem trước chính thức do runtime Lumix dựng với giờ mô phỏng. Chưa xác nhận phần cứng RTC/NTP ngoài thiết bị.

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #0b1421"></div>
<div rect="9,16,46,2" style="background: #85afce"></div>
<div rect="7,23,50,14"><text style="font-family: pixel8; text-align: center; color: #dcecff">BLUE</text></div>
<div rect="136,45,48,2" style="background: #f19e62"></div>
<div rect="136,19,48,16"><text style="font-family: pixel8; text-align: center; color: #85afce">PLAN</text></div>
<div rect="64,0,64,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { face_blueprint_window_face_setup, face_blueprint_window_face_tick, face_blueprint_window_face_paint } from "clock/face-blueprint-window";
function init() { face_blueprint_window_face_setup(cv.w,cv.h); }
function update(dt: time) { face_blueprint_window_face_tick(); }
function draw() { face_blueprint_window_face_paint(); }
</script>
</scene>
```

Cảnh thử: `packages/TESTS/scenes/clock-face-blueprint-window.dom`.
