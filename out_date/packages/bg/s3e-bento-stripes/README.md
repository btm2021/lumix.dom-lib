# Khay cơm ngăn

Nền vẽ phủ kín; đặt nội dung sau canvas để chữ rõ. Các chi tiết dịch chuyển theo chu kỳ, giữ trung tâm đủ yên cho tiêu đề. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** menu cơm hộp, sushi hoặc ăn trưa. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Khay chia một ngăn lớn và hai ngăn nhỏ. Các món phụ giữ vị trí riêng, cơm và rau thay đổi sắc sáng theo nhịp.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s3e-bento-stripes";
function init() { setup(cv.w, cv.h, 3464); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/bg-s3e-bento-stripes.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check bg/s3e-bento-stripes.
