# Lịch phục vụ cuối tuần

Dùng thời gian địa phương của card qua sys/util. Khi card chưa có giờ, hiển thị --:--; gói không đặt hoặc tự chỉnh giờ cho card. Bản xem trước devkit mô phỏng giờ bắt đầu 08:00 ngày 17/12/2026, không xác nhận RTC/NTP trên card thật.

**Dùng cho:** ngày trong tuần và giờ có hiện giây. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Ghi T2–T7 hoặc CN trước giờ; màu dịu hơn trong tuần và ấm hơn thứ bảy/chủ nhật. Không xác định ngày nghỉ lễ.

## Tích hợp

~~~dom
<div rect="0,15,192,26"><text id="digital" max="18" style="font-family: pixel16; text-align: center; color: #d8a9c5">00:00:00</text></div>
<script>
import { s3e_weekend_service_setup, s3e_weekend_service_tick } from "clock/s3e-weekend-service";
function init() { s3e_weekend_service_setup(#digital); }
function update(dt: time) { s3e_weekend_service_tick(); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/clock-s3e-weekend-service.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check clock/s3e-weekend-service.
