# Từ lúc mở quầy

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** thời gian đã mở kể từ 08:00; trước giờ hiển thị chờ. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Đếm thời gian đã qua kể từ 08:00, cùng ngày địa phương. Trước mốc hiển thị CHO MO; sau nửa đêm tự trở lại chế độ chờ.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #e4c79d">00:00:00</text></div>
<script>
import { s3e_counter_elapsed_setup, s3e_counter_elapsed_tick } from "clock/s3e-counter-elapsed";
function init() { s3e_counter_elapsed_setup(#digital); }
function update(dt: time) { s3e_counter_elapsed_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s3e-counter-elapsed.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s3e-counter-elapsed.
