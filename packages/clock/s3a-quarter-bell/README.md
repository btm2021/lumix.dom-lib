# clock/s3a-quarter-bell 0.1.0

Hiển thị giờ thật và thời gian tới mốc 15 phút tiếp theo, không phải giờ tàu đi.

## API

- `s3a_quarter_bell_setup(mainv0: el, auxv0: el)`: hai phần tử chữ (chừa đủ chỗ cho giá trị dài nhất).
- `s3a_quarter_bell_tick()`: đọc giây từ giờ địa phương của card qua sys/util, chỉ ghi lại khi giây đổi. Khi không có giờ hiển thị `--:--` và dấu chờ ở dòng phụ.

Devkit chạy thời gian giả lập bắt đầu 08:00:00, rồi tăng theo thời gian mô phỏng. Ảnh bìa không phải giờ thực trên thiết bị.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #08151a"></div>
<div rect="7,5,178,54" style="background: #3b1e2c"></div>
<div rect="10,8,29,2" style="background: #dc9aa2"></div>
<div rect="153,53,29,2" style="background: #dc9aa2"></div>
<div rect="26,44,140,14" style="background: #08151a"></div>
<div rect="4,6,184,13"><text style="font-family: pixel8; text-align: center; color: #dc9aa2">MỐC 15 PHÚT</text></div>
<div rect="3,21,186,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #ffcfcb">00:00</text></div>
<div rect="14,45,164,13"><text id="aux" style="font-family: pixel8; text-align: center; color: #dc9aa2">CON 00:00</text></div>
</scene>
<script>
import { s3a_quarter_bell_setup, s3a_quarter_bell_tick } from "clock/s3a-quarter-bell";
function init() { s3a_quarter_bell_setup(#readout, #aux); }
function update(dt: time) { s3a_quarter_bell_tick(); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/clock-s3a-quarter-bell.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
