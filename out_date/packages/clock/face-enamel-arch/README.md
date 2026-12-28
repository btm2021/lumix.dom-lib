# Mặt số men ngà

`clock/face-enamel-arch@0.1.0`. Họ mặt số: Cổ điển. Bốn mắt men ngà có nét gạch đôi; kim giây gọn ở trong mặt sứ.

## Dùng mặt đồng hồ

- Canvas vuông 64×64 (cảnh thử 192×64). Bố cục ngang cũng đặt mặt số ở giữa canvas, bán kính tính theo chiều ngắn.
- `face_enamel_arch_face_setup(w: int, h: int)` khởi tạo. `face_enamel_arch_face_tick()` đọc giờ địa phương thiết bị qua `sys/util`; chỉ vẽ lại khi giây đổi. `face_enamel_arch_face_paint()` gọi từ `draw()` của canvas.
- `face_enamel_arch_face_sample(s: int)` cấp giờ bằng số giây trong ngày cho kiểm thử, `-1` trả về nguồn thiết bị. Cảnh sản phẩm không gọi hàm này.
- Tích hợp host chỉ nhận chữ: `face_enamel_arch_setup(e: el)` và `face_enamel_arch_tick()` hiện HH:MM:SS, không tạo canvas. Scene dưới đây là cách nhúng mặt số; trường `register.canvas` mô tả API, không khẳng định Store hiện tự dựng canvas.
- Không có giờ thì bỏ kim; ảnh xem trước chính thức do runtime Lumix dựng với giờ mô phỏng. Chưa xác nhận phần cứng RTC/NTP ngoài thiết bị.

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #141310"></div>
<div rect="9,16,46,2" style="background: #a89a70"></div>
<div rect="7,23,50,14"><text style="font-family: pixel8; text-align: center; color: #f3e3b7">MEN</text></div>
<div rect="136,45,48,2" style="background: #da9255"></div>
<div rect="136,19,48,16"><text style="font-family: pixel8; text-align: center; color: #a89a70">NGA</text></div>
<div rect="64,0,64,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { face_enamel_arch_face_setup, face_enamel_arch_face_tick, face_enamel_arch_face_paint } from "clock/face-enamel-arch";
function init() { face_enamel_arch_face_setup(cv.w,cv.h); }
function update(dt: time) { face_enamel_arch_face_tick(); }
function draw() { face_enamel_arch_face_paint(); }
</script>
</scene>
```

Cảnh thử: `packages/TESTS/scenes/clock-face-enamel-arch.dom`.
