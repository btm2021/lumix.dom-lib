# Giờ đến cơm trưa

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** đếm đến 11:00 rồi đổi sang đồng hồ phục vụ. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Trước 11:00 hiển thị dấu trừ và thời gian đến giờ, sau 11:00 hiện dấu cộng. Không dùng mốc múi giờ cố định ngoài giờ card.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #e2c193">00:00:00</text></div>
<script>
import { s3e_rice_lunch_window_setup, s3e_rice_lunch_window_tick } from "clock/s3e-rice-lunch-window";
function init() { s3e_rice_lunch_window_setup(#digital); }
function update(dt: time) { s3e_rice_lunch_window_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s3e-rice-lunch-window.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s3e-rice-lunch-window.
