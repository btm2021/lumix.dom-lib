# Chuyển chữ qua gáy

`typo/s3c-gutter-transfer@0.1.0`

Hai nửa dòng lùi nhẹ ra khỏi gáy giữa, chỉ chuyển theo ngang để bảo toàn dấu tiếng Việt.

## API và thiết lập

- `s3c_gutter_transfer_add(e: el)`: đăng ký từng chữ hay từng từ theo thứ tự đọc (tối đa 24); lưu vị trí gốc.
- `s3c_gutter_transfer_setup(tempo: int, depthIn: int)`: khởi tạo chu kỳ và biên độ; gọi sau khi đã đăng ký hết.
- `s3c_gutter_transfer_step(dt: time)`: cập nhật trong `update`; mặc định dùng chữ tách phần tử để không cắt dấu.

- `tempo`: Chu kỳ (ms), mặc định `8100` (từ `3000` đến `12000`).
- `depth`: Biên độ (px hoặc mức nhấn), mặc định `5` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #1a1215"></div>
<div rect="12,8,42,2" style="background: #c47b85"></div>
<div rect="138,8,42,2" style="background: #c47b85"></div>
<div rect="47,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #f0d3cf">P</text></div>
<div rect="62,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #f0d3cf">H</text></div>
<div rect="77,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #f0d3cf">Ụ</text></div>
<div rect="100,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #f0d3cf">B</text></div>
<div rect="115,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #f0d3cf">Ả</text></div>
<div rect="130,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #f0d3cf">N</text></div>
<div rect="6,47,180,13"><text style="font-family: pixel8; text-align: center; color: #c47b85">RÃNH GÁY GIỮA</text></div>
</scene>
<script>
import { s3c_gutter_transfer_add, s3c_gutter_transfer_setup, s3c_gutter_transfer_step } from "typo/s3c-gutter-transfer";
function init() { s3c_gutter_transfer_add(#g0); s3c_gutter_transfer_add(#g1); s3c_gutter_transfer_add(#g2); s3c_gutter_transfer_add(#g3); s3c_gutter_transfer_add(#g4); s3c_gutter_transfer_add(#g5); s3c_gutter_transfer_setup(8100, 5); }
function update(dt: time) { s3c_gutter_transfer_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s3c-gutter-transfer.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
