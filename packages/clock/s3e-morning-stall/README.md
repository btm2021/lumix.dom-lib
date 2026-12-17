# Giờ mở sạp

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** biển giờ địa phương dạng 24 giờ. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Giờ hiển thị HH:MM:SS. Màu sáng hơn trong 08:00–10:59; đây là nhấn màu, không tự bật hoặc tắt quầy.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #bcd2a7">00:00:00</text></div>
<script>
import { s3e_morning_stall_setup, s3e_morning_stall_tick } from "clock/s3e-morning-stall";
function init() { s3e_morning_stall_setup(#digital); }
function update(dt: time) { s3e_morning_stall_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s3e-morning-stall.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s3e-morning-stall.
