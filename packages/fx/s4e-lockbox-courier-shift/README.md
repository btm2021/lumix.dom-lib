# Tủ nhận hàng mở ô

Hoạt cảnh minh họa bằng điểm và hình chữ nhật, không cần ảnh ngoài. Đặt trên khung riêng hoặc dưới lớp chữ. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** biển nhận bưu kiện và tủ tự lấy. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Tủ có từng cửa mở lệch nhịp, ô hàng ló lên bên trong. Không gửi mã mở tủ hoặc nhận dữ liệu từ phần cứng.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4e-lockbox-courier-shift";
function init() { setup(cv.w, cv.h, 4780); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/fx-s4e-lockbox-courier-shift.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check fx/s4e-lockbox-courier-shift.
