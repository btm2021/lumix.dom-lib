# clock/s3a-terminal-offset 0.1.0

Đồng hồ lệch phút so với giờ card, không tự suy múi giờ hay DST. Mặc định cộng 60 phút.

## API

- `s3a_terminal_offset_setup(mainv0: el, auxv0: el, offsetv: int)`: hai phần tử chữ (chừa đủ chỗ cho giá trị dài nhất). Số phút lệch: −720 đến +840.
- `s3a_terminal_offset_tick()`: đọc giây từ giờ địa phương của card qua sys/util, chỉ ghi lại khi giây đổi. Khi không có giờ hiển thị `--:--` và dấu chờ ở dòng phụ.

Devkit chạy thời gian giả lập bắt đầu 08:00:00, rồi tăng theo thời gian mô phỏng. Ảnh bìa không phải giờ thực trên thiết bị.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #130d1d"></div>
<div rect="7,5,178,54" style="background: #302241"></div>
<div rect="10,8,29,2" style="background: #ab92c8"></div>
<div rect="153,53,29,2" style="background: #ab92c8"></div>
<div rect="35,43,122,14" style="background: #130d1d"></div>
<div rect="7,7,178,13"><text style="font-family: pixel8; text-align: center; color: #ab92c8">GIỜ ĐỐI CHIẾU</text></div>
<div rect="8,18,176,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #ecd6ff">00:00:00</text></div>
<div rect="38,44,116,13"><text id="aux" style="font-family: pixel8; text-align: center; color: #ab92c8">+60 PHUT</text></div>
</scene>
<script>
import { s3a_terminal_offset_setup, s3a_terminal_offset_tick } from "clock/s3a-terminal-offset";
function init() { s3a_terminal_offset_setup(#readout, #aux, 60); }
function update(dt: time) { s3a_terminal_offset_tick(); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/clock-s3a-terminal-offset.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
