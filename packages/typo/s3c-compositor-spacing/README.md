# Căn chữ máy sắp

`typo/s3c-compositor-spacing@0.1.0`

Chữ giãn đều từ điểm giữa, kiểu dàn trang máy sắp chữ; không đổi độ cao.

## API và thiết lập

- `s3c_compositor_spacing_add(e: el)`: đăng ký từng chữ hay từng từ theo thứ tự đọc (tối đa 24); lưu vị trí gốc.
- `s3c_compositor_spacing_setup(tempo: int, depthIn: int)`: khởi tạo chu kỳ và biên độ; gọi sau khi đã đăng ký hết.
- `s3c_compositor_spacing_step(dt: time)`: cập nhật trong `update`; mặc định dùng chữ tách phần tử để không cắt dấu.

- `tempo`: Chu kỳ (ms), mặc định `4600` (từ `3000` đến `12000`).
- `depth`: Biên độ (px hoặc mức nhấn), mặc định `5` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #120d13"></div>
<div rect="12,8,42,2" style="background: #ad786f"></div>
<div rect="138,8,42,2" style="background: #ad786f"></div>
<div rect="47,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #f1dec9">T</text></div>
<div rect="62,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #f1dec9">Ạ</text></div>
<div rect="77,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #f1dec9">P</text></div>
<div rect="100,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #f1dec9">C</text></div>
<div rect="115,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #f1dec9">H</text></div>
<div rect="130,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #f1dec9">Í</text></div>
<div rect="6,47,180,13"><text style="font-family: pixel8; text-align: center; color: #ad786f">GIÃN KHOẢNG CÁCH</text></div>
</scene>
<script>
import { s3c_compositor_spacing_add, s3c_compositor_spacing_setup, s3c_compositor_spacing_step } from "typo/s3c-compositor-spacing";
function init() { s3c_compositor_spacing_add(#g0); s3c_compositor_spacing_add(#g1); s3c_compositor_spacing_add(#g2); s3c_compositor_spacing_add(#g3); s3c_compositor_spacing_add(#g4); s3c_compositor_spacing_add(#g5); s3c_compositor_spacing_setup(4600, 5); }
function update(dt: time) { s3c_compositor_spacing_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s3c-compositor-spacing.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
