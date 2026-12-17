# Mốc ngày tháng khu phố

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** biển thông tin ngày theo số và giây. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Đọc ngày từ sys/util, hiển thị YYYY-MM-DD cùng số giây hiện tại. Nếu chưa có ngày thì dùng dấu gạch.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #adc9cf">00:00:00</text></div>
<script>
import { s4e_downtown_index_date_setup, s4e_downtown_index_date_tick } from "clock/s4e-downtown-index-date";
function init() { s4e_downtown_index_date_setup(#digital); }
function update(dt: time) { s4e_downtown_index_date_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s4e-downtown-index-date.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s4e-downtown-index-date.
