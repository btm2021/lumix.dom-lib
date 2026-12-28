# Đếm đến phút 05

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** bảng hẹn nhận đồ phút 05 mỗi giờ. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Mốc đặt ở phút 05 mỗi giờ; đếm đi qua đầu giờ nếu đã lỡ mốc. Không gửi thông báo mạng.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #a7c5d2">00:00:00</text></div>
<script>
import { s4e_arrival_five_after_setup, s4e_arrival_five_after_tick } from "clock/s4e-arrival-five-after";
function init() { s4e_arrival_five_after_setup(#digital); }
function update(dt: time) { s4e_arrival_five_after_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s4e-arrival-five-after.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s4e-arrival-five-after.
