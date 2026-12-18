# Mặt số cụm cọc giờ tích lũy

`clock/face-hour-lattice-indicator@0.1.0`. Họ mặt số: Lai analog. Vòng lưới ngoài tô số giờ đã qua trong nửa ngày; cọc đọc giờ ở vòng trong.

## Dùng mặt đồng hồ

- Canvas vuông 64×64 (cảnh thử 192×64). Bố cục ngang cũng đặt mặt số ở giữa canvas, bán kính tính theo chiều ngắn.
- `face_hour_lattice_indicator_face_setup(w: int, h: int)` khởi tạo. `face_hour_lattice_indicator_face_tick()` đọc giờ địa phương thiết bị qua `sys/util`; chỉ vẽ lại khi giây đổi. `face_hour_lattice_indicator_face_paint()` gọi từ `draw()` của canvas.
- `face_hour_lattice_indicator_face_sample(s: int)` cấp giờ bằng số giây trong ngày cho kiểm thử, `-1` trả về nguồn thiết bị. Cảnh sản phẩm không gọi hàm này.
- Tích hợp host chỉ nhận chữ: `face_hour_lattice_indicator_setup(e: el)` và `face_hour_lattice_indicator_tick()` hiện HH:MM:SS, không tạo canvas. Scene dưới đây là cách nhúng mặt số; trường `register.canvas` mô tả API, không khẳng định Store hiện tự dựng canvas.
- Không có giờ thì bỏ kim; ảnh xem trước chính thức do runtime Lumix dựng với giờ mô phỏng. Chưa xác nhận phần cứng RTC/NTP ngoài thiết bị.

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #171b13"></div>
<div rect="9,16,46,2" style="background: #bdc788"></div>
<div rect="7,23,50,14"><text style="font-family: pixel8; text-align: center; color: #e9eac7">LATT</text></div>
<div rect="136,45,48,2" style="background: #dc6b59"></div>
<div rect="136,19,48,16"><text style="font-family: pixel8; text-align: center; color: #bdc788">H-12</text></div>
<div rect="64,0,64,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { face_hour_lattice_indicator_face_setup, face_hour_lattice_indicator_face_tick, face_hour_lattice_indicator_face_paint } from "clock/face-hour-lattice-indicator";
function init() { face_hour_lattice_indicator_face_setup(cv.w,cv.h); }
function update(dt: time) { face_hour_lattice_indicator_face_tick(); }
function draw() { face_hour_lattice_indicator_face_paint(); }
</script>
</scene>
```

Cảnh thử: `packages/TESTS/scenes/clock-face-hour-lattice-indicator.dom`.
