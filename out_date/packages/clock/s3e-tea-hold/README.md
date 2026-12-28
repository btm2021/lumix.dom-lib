# Mẻ trà đang ủ

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** chu kỳ lặp 10 phút theo đồng hồ hệ thống. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Thời gian đếm đến biên 10 phút của đồng hồ. Mốc đúng rơi vào 00:00, không phải bộ hẹn giờ bắt đầu bằng thao tác người dùng.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #b4d3c7">00:00:00</text></div>
<script>
import { s3e_tea_hold_setup, s3e_tea_hold_tick } from "clock/s3e-tea-hold";
function init() { s3e_tea_hold_setup(#digital); }
function update(dt: time) { s3e_tea_hold_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s3e-tea-hold.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s3e-tea-hold.
