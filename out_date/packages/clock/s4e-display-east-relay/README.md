# Giờ nhánh +07:00

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** chỉ giờ UTC+7 khi card nguồn đặt UTC. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Chỉ dùng nhãn UTC+7 nếu card nguồn đang đặt UTC. Công thức cộng 7 giờ rồi cuộn qua ngày, không đọc múi giờ IANA.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #c2b0d2">00:00:00</text></div>
<script>
import { s4e_display_east_relay_setup, s4e_display_east_relay_tick } from "clock/s4e-display-east-relay";
function init() { s4e_display_east_relay_setup(#digital); }
function update(dt: time) { s4e_display_east_relay_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s4e-display-east-relay.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s4e-display-east-relay.
