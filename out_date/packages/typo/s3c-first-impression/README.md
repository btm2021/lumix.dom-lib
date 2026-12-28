# Ấn tượng con chữ đầu

`typo/s3c-first-impression@0.1.0`

Chữ đầu nhô lên, bắt màu mực vàng; chữ đôi phía sau hạ rất nhẹ để giữ cân khi nhìn xa.

## API và thiết lập

- `s3c_first_impression_add(e: el)`: đăng ký từng chữ hay từng từ theo thứ tự đọc (tối đa 24); lưu vị trí gốc.
- `s3c_first_impression_setup(tempo: int, depthIn: int)`: khởi tạo chu kỳ và biên độ; gọi sau khi đã đăng ký hết.
- `s3c_first_impression_step(dt: time)`: cập nhật trong `update`; mặc định dùng chữ tách phần tử để không cắt dấu.

- `tempo`: Chu kỳ (ms), mặc định `6500` (từ `3000` đến `12000`).
- `depth`: Biên độ (px hoặc mức nhấn), mặc định `6` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #18120e"></div>
<div rect="12,8,42,2" style="background: #ca9156"></div>
<div rect="138,8,42,2" style="background: #ca9156"></div>
<div rect="51,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #f6e1ba">C</text></div>
<div rect="66,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #f6e1ba">H</text></div>
<div rect="81,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #f6e1ba">Ư</text></div>
<div rect="96,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #f6e1ba">Ơ</text></div>
<div rect="111,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #f6e1ba">N</text></div>
<div rect="126,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #f6e1ba">G</text></div>
<div rect="6,47,180,13"><text style="font-family: pixel8; text-align: center; color: #ca9156">CHỮ CÁI MỞ ĐẦU</text></div>
</scene>
<script>
import { s3c_first_impression_add, s3c_first_impression_setup, s3c_first_impression_step } from "typo/s3c-first-impression";
function init() { s3c_first_impression_add(#g0); s3c_first_impression_add(#g1); s3c_first_impression_add(#g2); s3c_first_impression_add(#g3); s3c_first_impression_add(#g4); s3c_first_impression_add(#g5); s3c_first_impression_setup(6500, 6); }
function update(dt: time) { s3c_first_impression_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s3c-first-impression.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
