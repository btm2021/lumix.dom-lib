# Cổng sáng 06:00

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** biển mốc mở lối sáng. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Trước 06:00 hiện số âm tới giờ mở, sau đó hiện thời gian đã qua. Không gạt lệnh mở cửa vật lý.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #a6c1ad">00:00:00</text></div>
<script>
import { s4e_passage_sunrise_gate_setup, s4e_passage_sunrise_gate_tick } from "clock/s4e-passage-sunrise-gate";
function init() { s4e_passage_sunrise_gate_setup(#digital); }
function update(dt: time) { s4e_passage_sunrise_gate_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s4e-passage-sunrise-gate.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s4e-passage-sunrise-gate.
