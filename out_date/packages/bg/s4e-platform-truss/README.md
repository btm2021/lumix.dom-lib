# Giàn bến ngang

Nền vẽ phủ kín; đặt nội dung sau canvas để chữ rõ. Các chi tiết dịch chuyển theo chu kỳ, giữ trung tâm đủ yên cho tiêu đề. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** biển lên tầng hoặc chỉ bến. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Dầm trên dưới đứng yên. Các đường chéo kết thành nhịp giàn; chỉ dấu nhỏ dịch dọc ở dưới cầu.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s4e-platform-truss";
function init() { setup(cv.w, cv.h, 5112); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/bg-s4e-platform-truss.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check bg/s4e-platform-truss.
