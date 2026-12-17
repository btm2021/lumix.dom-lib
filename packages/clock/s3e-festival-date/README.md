# Lịch hội chợ

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** ngày địa phương kèm giờ và phút. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Định dạng DD/MM HH:MM:SS; dấu giữa giờ, phút và giây đổi theo giây. Khi hệ thống chưa cung cấp ngày thì không giả định ngày.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #ead6ac">00:00:00</text></div>
<script>
import { s3e_festival_date_setup, s3e_festival_date_tick } from "clock/s3e-festival-date";
function init() { s3e_festival_date_setup(#digital); }
function update(dt: time) { s3e_festival_date_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s3e-festival-date.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s3e-festival-date.
