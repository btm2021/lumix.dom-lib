# Đồng hồ phố đêm

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** format 12 giờ sáng/chiều. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Giờ hiển thị theo thang 12 giờ, có AM/PM và đổi sắc nhẹ theo giây. Không đổi múi giờ tự động.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #e8bbc9">00:00:00</text></div>
<script>
import { s3e_night_market_12h_setup, s3e_night_market_12h_tick } from "clock/s3e-night-market-12h";
function init() { s3e_night_market_12h_setup(#digital); }
function update(dt: time) { s3e_night_market_12h_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s3e-night-market-12h.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s3e-night-market-12h.
