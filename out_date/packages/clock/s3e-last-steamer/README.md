# Mẻ hấp tiếp theo

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** mẻ hấp định kỳ mỗi 15 phút. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Biên hấp đặt ở phút 00/15/30/45. Màu cam báo còn tối đa 60 giây; không kết nối hoặc điều khiển xửng.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #deb5a2">00:00:00</text></div>
<script>
import { s3e_last_steamer_setup, s3e_last_steamer_tick } from "clock/s3e-last-steamer";
function init() { s3e_last_steamer_setup(#digital); }
function update(dt: time) { s3e_last_steamer_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s3e-last-steamer.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s3e-last-steamer.
