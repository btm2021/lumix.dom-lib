# Dòng chữ lượn lụa

`typo/s3c-ribbon-dip@0.1.0`

Một vùng trũng mềm lướt qua dòng, các chữ đứng lại đúng vị trí sau khi vùng đi qua.

## API và thiết lập

- `s3c_ribbon_dip_add(e: el)`: đăng ký từng chữ hay từng từ theo thứ tự đọc (tối đa 24); lưu vị trí gốc.
- `s3c_ribbon_dip_setup(tempo: int, depthIn: int)`: khởi tạo chu kỳ và biên độ; gọi sau khi đã đăng ký hết.
- `s3c_ribbon_dip_step(dt: time)`: cập nhật trong `update`; mặc định dùng chữ tách phần tử để không cắt dấu.

- `tempo`: Chu kỳ (ms), mặc định `5800` (từ `3000` đến `12000`).
- `depth`: Biên độ (px hoặc mức nhấn), mặc định `6` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #13111c"></div>
<div rect="12,8,42,2" style="background: #ae9acd"></div>
<div rect="138,8,42,2" style="background: #ae9acd"></div>
<div rect="47,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #e5daf5">L</text></div>
<div rect="62,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #e5daf5">Ụ</text></div>
<div rect="77,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #e5daf5">A</text></div>
<div rect="100,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #e5daf5">M</text></div>
<div rect="115,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #e5daf5">Ự</text></div>
<div rect="130,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #e5daf5">C</text></div>
<div rect="6,47,180,13"><text style="font-family: pixel8; text-align: center; color: #ae9acd">VẾT TRŨNG CHUYỂN</text></div>
</scene>
<script>
import { s3c_ribbon_dip_add, s3c_ribbon_dip_setup, s3c_ribbon_dip_step } from "typo/s3c-ribbon-dip";
function init() { s3c_ribbon_dip_add(#g0); s3c_ribbon_dip_add(#g1); s3c_ribbon_dip_add(#g2); s3c_ribbon_dip_add(#g3); s3c_ribbon_dip_add(#g4); s3c_ribbon_dip_add(#g5); s3c_ribbon_dip_setup(5800, 6); }
function update(dt: time) { s3c_ribbon_dip_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s3c-ribbon-dip.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
