# Nhịp chờ nửa phút

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** biển hướng vào bến. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Đếm tới biên 00 hoặc 30 giây, về 0 đúng biên. Không là lịch xe chạy thực.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #a7c7c9">00:00:00</text></div>
<script>
import { s4e_platform_halfminute_setup, s4e_platform_halfminute_tick } from "clock/s4e-platform-halfminute";
function init() { s4e_platform_halfminute_setup(#digital); }
function update(dt: time) { s4e_platform_halfminute_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s4e-platform-halfminute.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s4e-platform-halfminute.
