# Mặt số vệ tinh tiếp tuyến

`clock/face-tangent-satellites@0.1.0`. Họ mặt số: Quỹ đạo và vòng cung. Mỗi trạm có đoạn tiếp tuyến ngắn, tạo mặt quỹ đạo nhưng vẫn đọc đủ cọc giờ.

## Dùng mặt đồng hồ

- Canvas vuông 64×64 (cảnh thử 192×64). Bố cục ngang cũng đặt mặt số ở giữa canvas, bán kính tính theo chiều ngắn.
- `face_tangent_satellites_face_setup(w: int, h: int)` khởi tạo. `face_tangent_satellites_face_tick()` đọc giờ địa phương thiết bị qua `sys/util`; chỉ vẽ lại khi giây đổi. `face_tangent_satellites_face_paint()` gọi từ `draw()` của canvas.
- `face_tangent_satellites_face_sample(s: int)` cấp giờ bằng số giây trong ngày cho kiểm thử, `-1` trả về nguồn thiết bị. Cảnh sản phẩm không gọi hàm này.
- Tích hợp host chỉ nhận chữ: `face_tangent_satellites_setup(e: el)` và `face_tangent_satellites_tick()` hiện HH:MM:SS, không tạo canvas. Scene dưới đây là cách nhúng mặt số; trường `register.canvas` mô tả API, không khẳng định Store hiện tự dựng canvas.
- Không có giờ thì bỏ kim; ảnh xem trước chính thức do runtime Lumix dựng với giờ mô phỏng. Chưa xác nhận phần cứng RTC/NTP ngoài thiết bị.

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #0f1714"></div>
<div rect="9,16,46,2" style="background: #83ae83"></div>
<div rect="7,23,50,14"><text style="font-family: pixel8; text-align: center; color: #e4eecf">TANG</text></div>
<div rect="136,45,48,2" style="background: #edc174"></div>
<div rect="136,19,48,16"><text style="font-family: pixel8; text-align: center; color: #83ae83">ORBIT</text></div>
<div rect="64,0,64,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { face_tangent_satellites_face_setup, face_tangent_satellites_face_tick, face_tangent_satellites_face_paint } from "clock/face-tangent-satellites";
function init() { face_tangent_satellites_face_setup(cv.w,cv.h); }
function update(dt: time) { face_tangent_satellites_face_tick(); }
function draw() { face_tangent_satellites_face_paint(); }
</script>
</scene>
```

Cảnh thử: `packages/TESTS/scenes/clock-face-tangent-satellites.dom`.
