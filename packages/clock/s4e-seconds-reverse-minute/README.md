# Mặt số giây ngược

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** biển đệm giữa hai lượt. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Bộ đếm giây chạy từ 59 về 0 trong từng phút để đọc nhịp đổi lượt. Ký hiệu H là giờ, S là giây còn lại trong phút.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #bdafcf">00:00:00</text></div>
<script>
import { s4e_seconds_reverse_minute_setup, s4e_seconds_reverse_minute_tick } from "clock/s4e-seconds-reverse-minute";
function init() { s4e_seconds_reverse_minute_setup(#digital); }
function update(dt: time) { s4e_seconds_reverse_minute_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s4e-seconds-reverse-minute.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s4e-seconds-reverse-minute.
