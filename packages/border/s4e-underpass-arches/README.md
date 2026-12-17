# Viền vòm hầm phố

Giữ trống vùng giữa cho nội dung và chuyển động ở mép. Canvas có nền đục: xếp lớp chữ phía trên, chừa 12 px trên màn 192 × 64. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** khung bảng hướng hầm bộ hành. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Hàng vòm nông trôi nhẹ theo cạnh; các viên khóa vòm làm điểm chặn. Chữ nằm ngoài mép vòm.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/s4e-underpass-arches";
function init() { setup(cv.w, cv.h, 5112); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/border-s4e-underpass-arches.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check border/s4e-underpass-arches.
