# Đến lượt đổi biển

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** đếm ngược đến đầu giờ kế tiếp. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Đếm đến đầu giờ kế tiếp. Tại đúng đầu giờ, bắt đầu chu kỳ còn 60 phút mới; không điều khiển đổi cảnh thật.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #bbc9df">00:00:00</text></div>
<script>
import { s3e_market_next_hour_setup, s3e_market_next_hour_tick } from "clock/s3e-market-next-hour";
function init() { s3e_market_next_hour_setup(#digital); }
function update(dt: time) { s3e_market_next_hour_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s3e-market-next-hour.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s3e-market-next-hour.
