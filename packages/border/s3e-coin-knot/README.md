# Viền xu xâu

Giữ trống vùng giữa cho nội dung và chuyển động ở mép. Canvas có nền đục: xếp lớp chữ phía trên, chừa 12 px trên màn 192 × 64. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** mừng khai trương, chợ Tết và bảng quà. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Mỗi đồng xu có lỗ vuông và mép vàng trầm. Trên cùng một nhịp, các đồng vừa chạy ngang vừa nhấp nhẹ riêng rẽ.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/s3e-coin-knot";
function init() { setup(cv.w, cv.h, 3780); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/border-s3e-coin-knot.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check border/s3e-coin-knot.
