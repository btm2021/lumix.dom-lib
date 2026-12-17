# Tô sáng mục lục

`typo/s3c-histoire-highlight@0.1.0`

Độ sáng đổi theo từng cụm như khi dò mục lục; vị trí chữ giữ nguyên.

## API và thiết lập

- `s3c_histoire_highlight_add(e: el)`: đăng ký từng chữ hay từng từ theo thứ tự đọc (tối đa 24); lưu vị trí gốc.
- `s3c_histoire_highlight_setup(tempo: int)`: khởi tạo chu kỳ; gọi sau khi đã đăng ký hết.
- `s3c_histoire_highlight_step(dt: time)`: cập nhật trong `update`; mặc định dùng chữ tách phần tử để không cắt dấu.

- `tempo`: Chu kỳ (ms), mặc định `5100` (từ `3000` đến `12000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #101616"></div>
<div rect="12,8,42,2" style="background: #6da48d"></div>
<div rect="138,8,42,2" style="background: #6da48d"></div>
<div rect="47,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #d8eadf">M</text></div>
<div rect="62,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #d8eadf">Ụ</text></div>
<div rect="77,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #d8eadf">C</text></div>
<div rect="100,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #d8eadf">L</text></div>
<div rect="115,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #d8eadf">Ụ</text></div>
<div rect="130,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #d8eadf">C</text></div>
<div rect="6,47,180,13"><text style="font-family: pixel8; text-align: center; color: #6da48d">NHÓM MỤC ĐANG ĐỌC</text></div>
</scene>
<script>
import { s3c_histoire_highlight_add, s3c_histoire_highlight_setup, s3c_histoire_highlight_step } from "typo/s3c-histoire-highlight";
function init() { s3c_histoire_highlight_add(#g0); s3c_histoire_highlight_add(#g1); s3c_histoire_highlight_add(#g2); s3c_histoire_highlight_add(#g3); s3c_histoire_highlight_add(#g4); s3c_histoire_highlight_add(#g5); s3c_histoire_highlight_setup(5100); }
function update(dt: time) { s3c_histoire_highlight_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s3c-histoire-highlight.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
