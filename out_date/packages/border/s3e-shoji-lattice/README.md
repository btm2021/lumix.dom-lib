# Khung song cửa giấy

Giữ trống vùng giữa cho nội dung và chuyển động ở mép. Canvas có nền đục: xếp lớp chữ phía trên, chừa 12 px trên màn 192 × 64. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** bảng hướng dẫn trà thất hoặc cửa hàng thủ công. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Nan giấy ở hai mép chuyển độ rộng thay vì kéo cả khung. Hợp với biển tối giản và khoảng trắng rộng.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/s3e-shoji-lattice";
function init() { setup(cv.w, cv.h, 3952); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/border-s3e-shoji-lattice.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check border/s3e-shoji-lattice.
