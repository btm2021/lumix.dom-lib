# Gọi xe bằng đèn

Hoạt cảnh minh họa bằng điểm và hình chữ nhật, không cần ảnh ngoài. Đặt trên khung riêng hoặc dưới lớp chữ. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** biển điểm đón xe. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Xe đồ họa chạy trong một làn, có bánh, đèn nóc và phản quang ở đầu. Không lấy dữ liệu xe hoặc thông báo đặt xe.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4e-taxi-roof-hail";
function init() { setup(cv.w, cv.h, 3072); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/fx-s4e-taxi-roof-hail.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check fx/s4e-taxi-roof-hail.
