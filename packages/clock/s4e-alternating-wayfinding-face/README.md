# Mặt giờ đổi nhịp

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** biển xen giờ và hướng đi. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Mỗi chu kỳ 12 giây dành nửa đầu cho giờ và nửa sau cho chỉ dẫn A >, vẫn kèm giây hiện tại. Sửa cảnh để áp dụng vào biển khu thật.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #acc5de">00:00:00</text></div>
<script>
import { s4e_alternating_wayfinding_face_setup, s4e_alternating_wayfinding_face_tick } from "clock/s4e-alternating-wayfinding-face";
function init() { s4e_alternating_wayfinding_face_setup(#digital); }
function update(dt: time) { s4e_alternating_wayfinding_face_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s4e-alternating-wayfinding-face.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s4e-alternating-wayfinding-face.
