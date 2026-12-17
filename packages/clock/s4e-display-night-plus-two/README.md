# Giờ điểm đến +2

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** cộng 2 giờ vào giờ địa phương của card. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Cộng hai giờ trên giờ thiết bị và cuộn sau nửa đêm. Màu giờ sớm và giờ tối dịu hơn.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #b9afd8">00:00:00</text></div>
<script>
import { s4e_display_night_plus_two_setup, s4e_display_night_plus_two_tick } from "clock/s4e-display-night-plus-two";
function init() { s4e_display_night_plus_two_setup(#digital); }
function update(dt: time) { s4e_display_night_plus_two_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s4e-display-night-plus-two.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s4e-display-night-plus-two.
