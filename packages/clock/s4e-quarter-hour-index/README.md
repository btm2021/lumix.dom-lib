# Chỉ số phần tư giờ

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** biển nhịp kiểm soát lưu lượng. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Q1 đến Q4 là bốn khoảng 15 phút của từng giờ. Phút và giây vẫn theo đồng hồ, không đếm lại từ đầu khe.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #a0b9d8">00:00:00</text></div>
<script>
import { s4e_quarter_hour_index_setup, s4e_quarter_hour_index_tick } from "clock/s4e-quarter-hour-index";
function init() { s4e_quarter_hour_index_setup(#digital); }
function update(dt: time) { s4e_quarter_hour_index_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s4e-quarter-hour-index.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s4e-quarter-hour-index.
