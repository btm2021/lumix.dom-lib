# Bản đồ men màu

Nền vẽ phủ kín; đặt nội dung sau canvas để chữ rõ. Các chi tiết dịch chuyển theo chu kỳ, giữ trung tâm đủ yên cho tiêu đề. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** biển trạm và hướng dẫn tầng. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Ba tuyến có độ cao khác nhau và một góc rẽ cố định. Nút nhấn chạy theo tuyến tương ứng; không dùng làm bản đồ đường thật.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s4e-enamel-network";
function init() { setup(cv.w, cv.h, 3952); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/bg-s4e-enamel-network.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check bg/s4e-enamel-network.
