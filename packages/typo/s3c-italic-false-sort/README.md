# Con chữ nghiêng theo bậc

`typo/s3c-italic-false-sort@0.1.0`

Không xoay chữ. Các cao độ bậc thang tạo dáng dòng chữ như mẫu thử con chữ đúc.

## API và thiết lập

- `s3c_italic_false_sort_add(e: el)`: đăng ký từng chữ hay từng từ theo thứ tự đọc (tối đa 24); lưu vị trí gốc.
- `s3c_italic_false_sort_setup(tempo: int, depthIn: int)`: khởi tạo chu kỳ và biên độ; gọi sau khi đã đăng ký hết.
- `s3c_italic_false_sort_step(dt: time)`: cập nhật trong `update`; mặc định dùng chữ tách phần tử để không cắt dấu.

- `tempo`: Chu kỳ (ms), mặc định `6000` (từ `3000` đến `12000`).
- `depth`: Biên độ (px hoặc mức nhấn), mặc định `3` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #10141a"></div>
<div rect="12,8,42,2" style="background: #88a8cc"></div>
<div rect="138,8,42,2" style="background: #88a8cc"></div>
<div rect="39,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #d9ecfb">H</text></div>
<div rect="54,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #d9ecfb">Ì</text></div>
<div rect="69,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #d9ecfb">N</text></div>
<div rect="84,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #d9ecfb">H</text></div>
<div rect="107,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #d9ecfb">C</text></div>
<div rect="122,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #d9ecfb">H</text></div>
<div rect="137,15,16,26"><text id="g6" style="font-family: pixel16; text-align: center; color: #d9ecfb">Ữ</text></div>
<div rect="6,47,180,13"><text style="font-family: pixel8; text-align: center; color: #88a8cc">BẬC XƯỞNG CHỮ</text></div>
</scene>
<script>
import { s3c_italic_false_sort_add, s3c_italic_false_sort_setup, s3c_italic_false_sort_step } from "typo/s3c-italic-false-sort";
function init() { s3c_italic_false_sort_add(#g0); s3c_italic_false_sort_add(#g1); s3c_italic_false_sort_add(#g2); s3c_italic_false_sort_add(#g3); s3c_italic_false_sort_add(#g4); s3c_italic_false_sort_add(#g5); s3c_italic_false_sort_add(#g6); s3c_italic_false_sort_setup(6000, 3); }
function update(dt: time) { s3c_italic_false_sort_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s3c-italic-false-sort.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
