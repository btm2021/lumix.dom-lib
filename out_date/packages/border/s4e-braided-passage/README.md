# Viền bó tuyến

Giữ trống vùng giữa cho nội dung và chuyển động ở mép. Canvas có nền đục: xếp lớp chữ phía trên, chừa 12 px trên màn 192 × 64. Chu kỳ nhận số mili giây từ 1.800 đến 10.000.

**Dùng cho:** khung cho bảng vào lối giao nhau. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Hai dòng dây dệt đổi phía tại những điểm chuyển tuyến. Để giữ chữ rõ, không đặt nội dung sát mép 12 px.

## Tích hợp

~~~dom
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/s4e-braided-passage";
function init() { setup(cv.w, cv.h, 3952); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/border-s4e-braided-passage.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check border/s4e-braided-passage.
