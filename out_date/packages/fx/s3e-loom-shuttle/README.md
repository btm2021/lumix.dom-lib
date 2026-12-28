# Con thoi dệt

Hoạt cảnh minh họa bằng điểm và hình chữ nhật, không cần ảnh ngoài. Đặt trên khung riêng hoặc dưới lớp chữ. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** biển vải lanh hoặc xưởng dệt. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Con thoi đổi chiều, kéo theo hai dải chỉ màu khác nhau trên khung sợi dọc. Phần chuyển động không vượt khỏi khung.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s3e-loom-shuttle";
function init() { setup(cv.w, cv.h, 3464); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/fx-s3e-loom-shuttle.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check fx/s3e-loom-shuttle.
