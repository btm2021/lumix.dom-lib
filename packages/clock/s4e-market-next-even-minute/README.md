# Hai phút điều phối

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** biển tuyến hàng quầy chợ. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Biên đổi lượt đặt ở mỗi phút chẵn. Đến đúng biên, hiển thị chu kỳ mới hai phút.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #aac6b6">00:00:00</text></div>
<script>
import { s4e_market_next_even_minute_setup, s4e_market_next_even_minute_tick } from "clock/s4e-market-next-even-minute";
function init() { s4e_market_next_even_minute_setup(#digital); }
function update(dt: time) { s4e_market_next_even_minute_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s4e-market-next-even-minute.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s4e-market-next-even-minute.
