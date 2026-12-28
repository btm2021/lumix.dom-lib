# Vạch qua phố

Nền vẽ phủ kín; đặt nội dung sau canvas để chữ rõ. Các chi tiết dịch chuyển theo chu kỳ, giữ trung tâm đủ yên cho tiêu đề. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** biển ưu tiên đi bộ và chỉ cửa ra. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Các vạch ngắn chéo lên ở phía trên và chéo xuống ở phía dưới. Chỉ là nền trang trí, không thay biển an toàn giao thông.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s4e-crosswalk-inset";
function init() { setup(cv.w, cv.h, 4624); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/bg-s4e-crosswalk-inset.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check bg/s4e-crosswalk-inset.
