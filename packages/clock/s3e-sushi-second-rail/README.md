# Nhịp giây quầy sushi

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** hiển thị phút:giây, nhấn màu theo sáu decile. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Dùng MM:SS, đổi màu tại các ngưỡng 10, 30, 50 giây. Không đổi độ sáng nền và không vẽ thêm hiệu ứng toàn khung.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #bbdfd2">00:00:00</text></div>
<script>
import { s3e_sushi_second_rail_setup, s3e_sushi_second_rail_tick } from "clock/s3e-sushi-second-rail";
function init() { s3e_sushi_second_rail_setup(#digital); }
function update(dt: time) { s3e_sushi_second_rail_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s3e-sushi-second-rail.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s3e-sushi-second-rail.
