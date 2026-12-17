# Khe nhận hàng 90 giây

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** biển cạnh tủ nhận hàng. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Đếm theo nhóm 90 giây tính từ nửa đêm, không tính từ lúc mở tủ. Tắt riêng bảng nếu không muốn hướng dẫn khi quầy đóng.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #ceabb8">00:00:00</text></div>
<script>
import { s4e_pickup_slot_90_setup, s4e_pickup_slot_90_tick } from "clock/s4e-pickup-slot-90";
function init() { s4e_pickup_slot_90_setup(#digital); }
function update(dt: time) { s4e_pickup_slot_90_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s4e-pickup-slot-90.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s4e-pickup-slot-90.
