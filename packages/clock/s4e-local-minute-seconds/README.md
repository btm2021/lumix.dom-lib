# Giây đã qua trong ngày

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** biển thông số khu vận hành. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Hiện số giây đã trôi qua từ 00:00 cùng ngày. Giữ năm vị trí chữ số để hàng chữ không nhảy khi đổi số.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #aad2db">00:00:00</text></div>
<script>
import { s4e_local_minute_seconds_setup, s4e_local_minute_seconds_tick } from "clock/s4e-local-minute-seconds";
function init() { s4e_local_minute_seconds_setup(#digital); }
function update(dt: time) { s4e_local_minute_seconds_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s4e-local-minute-seconds.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s4e-local-minute-seconds.
