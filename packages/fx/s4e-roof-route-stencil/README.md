# Mũi dẫn qua mái

Hoạt cảnh minh họa bằng điểm và hình chữ nhật, không cần ảnh ngoài. Đặt trên khung riêng hoặc dưới lớp chữ. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** biển lối tắt dưới mái che. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Mũi rẽ chia thành đầu chéo và cán ngang; cả cụm chạy giữa hai dấu mốc. Không thay chỉ dẫn thoát nạn bắt buộc.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4e-roof-route-stencil";
function init() { setup(cv.w, cv.h, 3464); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/fx-s4e-roof-route-stencil.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check fx/s4e-roof-route-stencil.
