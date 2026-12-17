# Ngõ vuông đổi làn

Nền vẽ phủ kín; đặt nội dung sau canvas để chữ rõ. Các chi tiết dịch chuyển theo chu kỳ, giữ trung tâm đủ yên cho tiêu đề. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** trang chỉ đường khu bán lẻ. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Chấm sáng leo qua các khúc vuông lệch cao độ. Để dùng trên biển chỉ khu thật, thêm chữ tên khu trên canvas.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s4e-district-jogs";
function init() { setup(cv.w, cv.h, 4780); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/bg-s4e-district-jogs.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check bg/s4e-district-jogs.
