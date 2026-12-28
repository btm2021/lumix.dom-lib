# Mặt số quỹ đạo chuyển trạm

`clock/face-split-orbit-transit@0.1.0`. Họ mặt số: Quỹ đạo và vòng cung. Các cổng trạm tạo khoảng trống vuông góc; chốt giây ở mé ngoài đi theo kim.

## Dùng mặt đồng hồ

- Canvas vuông 64×64 (cảnh thử 192×64). Bố cục ngang cũng đặt mặt số ở giữa canvas, bán kính tính theo chiều ngắn.
- `face_split_orbit_transit_face_setup(w: int, h: int)` khởi tạo. `face_split_orbit_transit_face_tick()` đọc giờ địa phương thiết bị qua `sys/util`; chỉ vẽ lại khi giây đổi. `face_split_orbit_transit_face_paint()` gọi từ `draw()` của canvas.
- `face_split_orbit_transit_face_sample(s: int)` cấp giờ bằng số giây trong ngày cho kiểm thử, `-1` trả về nguồn thiết bị. Cảnh sản phẩm không gọi hàm này.
- Tích hợp host chỉ nhận chữ: `face_split_orbit_transit_setup(e: el)` và `face_split_orbit_transit_tick()` hiện HH:MM:SS, không tạo canvas. Scene dưới đây là cách nhúng mặt số; trường `register.canvas` mô tả API, không khẳng định Store hiện tự dựng canvas.
- Không có giờ thì bỏ kim; ảnh xem trước chính thức do runtime Lumix dựng với giờ mô phỏng. Chưa xác nhận phần cứng RTC/NTP ngoài thiết bị.

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #171b13"></div>
<div rect="9,16,46,2" style="background: #bdc788"></div>
<div rect="7,23,50,14"><text style="font-family: pixel8; text-align: center; color: #e9eac7">GATE</text></div>
<div rect="136,45,48,2" style="background: #dc6b59"></div>
<div rect="136,19,48,16"><text style="font-family: pixel8; text-align: center; color: #bdc788">TRANS</text></div>
<div rect="64,0,64,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { face_split_orbit_transit_face_setup, face_split_orbit_transit_face_tick, face_split_orbit_transit_face_paint } from "clock/face-split-orbit-transit";
function init() { face_split_orbit_transit_face_setup(cv.w,cv.h); }
function update(dt: time) { face_split_orbit_transit_face_tick(); }
function draw() { face_split_orbit_transit_face_paint(); }
</script>
</scene>
```

Cảnh thử: `packages/TESTS/scenes/clock-face-split-orbit-transit.dom`.
