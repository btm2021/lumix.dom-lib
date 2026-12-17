# Bệ viền bảng chỉ mục

Giữ trống vùng giữa cho nội dung và chuyển động ở mép. Canvas có nền đục: xếp lớp chữ phía trên, chừa 12 px trên màn 192 × 64. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** khung bảng chỉ đường khu nhiều ô. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Ốp nhôm chạy qua từng điểm tán đinh cố định. Hợp với chỉ mục số quầy hoặc ghi tầng trưng bày.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/s4e-sliding-directory-bezel";
function init() { setup(cv.w, cv.h, 5184); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/border-s4e-sliding-directory-bezel.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check border/s4e-sliding-directory-bezel.
