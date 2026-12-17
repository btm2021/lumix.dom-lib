# clock/s3a-service-window 0.1.0

Bảng đếm đến đầu khoảng phục vụ theo giờ card. Khoảng đặt theo phút, mặc định 5; không đọc lịch tàu.

## API

- `s3a_service_window_setup(mainv0: el, auxv0: el, windowv: int)`: hai phần tử chữ (chừa đủ chỗ cho giá trị dài nhất). Chu kỳ 1–30 phút.
- `s3a_service_window_tick()`: đọc giây từ giờ địa phương của card qua sys/util, chỉ ghi lại khi giây đổi. Khi không có giờ hiển thị `--:--` và dấu chờ ở dòng phụ.

Devkit chạy thời gian giả lập bắt đầu 08:00:00, rồi tăng theo thời gian mô phỏng. Ảnh bìa không phải giờ thực trên thiết bị.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #151008"></div>
<div rect="7,5,178,54" style="background: #103e3b"></div>
<div rect="10,8,29,2" style="background: #7fc9ba"></div>
<div rect="153,53,29,2" style="background: #7fc9ba"></div>
<div rect="12,44,168,14" style="background: #151008"></div>
<div rect="6,5,180,13"><text style="font-family: pixel8; text-align: center; color: #7fc9ba">CỬA PHỤC VỤ</text></div>
<div rect="12,17,168,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #ccfff1">00:00:00</text></div>
<div rect="10,45,172,13"><text id="aux" style="font-family: pixel8; text-align: center; color: #7fc9ba">CON 00:00</text></div>
</scene>
<script>
import { s3a_service_window_setup, s3a_service_window_tick } from "clock/s3a-service-window";
function init() { s3a_service_window_setup(#readout, #aux, 5); }
function update(dt: time) { s3a_service_window_tick(); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/clock-s3a-service-window.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
