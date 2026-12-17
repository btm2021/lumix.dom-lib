# clock/s3a-dual-window 0.1.0

Cửa chính hiển thị giờ/phút, cửa phụ tách phút/giây theo như đồng hồ hẹn bật bảng.

## API

- `s3a_dual_window_setup(mainv0: el, auxv0: el)`: hai phần tử chữ (chừa đủ chỗ cho giá trị dài nhất).
- `s3a_dual_window_tick()`: đọc giây từ giờ địa phương của card qua sys/util, chỉ ghi lại khi giây đổi. Khi không có giờ hiển thị `--:--` và dấu chờ ở dòng phụ.

Devkit chạy thời gian giả lập bắt đầu 08:00:00, rồi tăng theo thời gian mô phỏng. Ảnh bìa không phải giờ thực trên thiết bị.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #0d1420"></div>
<div rect="7,5,178,54" style="background: #301e22"></div>
<div rect="10,8,29,2" style="background: #d4a296"></div>
<div rect="153,53,29,2" style="background: #d4a296"></div>
<div rect="106,20,75,29" style="background: #0d1420"></div>
<div rect="7,7,178,13"><text style="font-family: pixel8; text-align: center; color: #d4a296">HAI CỬA GIỜ</text></div>
<div rect="5,22,103,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #ffd6a4">00:00</text></div>
<div rect="109,27,77,13"><text id="aux" style="font-family: pixel8; text-align: center; color: #d4a296">00m 00s #1</text></div>
</scene>
<script>
import { s3a_dual_window_setup, s3a_dual_window_tick } from "clock/s3a-dual-window";
function init() { s3a_dual_window_setup(#readout, #aux); }
function update(dt: time) { s3a_dual_window_tick(); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/clock-s3a-dual-window.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
