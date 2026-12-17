# Con trỏ morasse

`typo/s3c-proof-cursor@0.1.0`

Con trỏ tô vàng lần lượt từng chữ, hai chữ phía sau lưu sắc mực nhạt.

## API và thiết lập

- `s3c_proof_cursor_add(e: el)`: đăng ký từng chữ hay từng từ theo thứ tự đọc (tối đa 24); lưu vị trí gốc.
- `s3c_proof_cursor_setup(tempo: int)`: khởi tạo chu kỳ; gọi sau khi đã đăng ký hết.
- `s3c_proof_cursor_step(dt: time)`: cập nhật trong `update`; mặc định dùng chữ tách phần tử để không cắt dấu.

- `tempo`: Chu kỳ (ms), mặc định `5300` (từ `3000` đến `12000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #14101a"></div>
<div rect="12,8,42,2" style="background: #c4a16a"></div>
<div rect="138,8,42,2" style="background: #c4a16a"></div>
<div rect="54,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #eee0d4">B</text></div>
<div rect="69,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #eee0d4">Ả</text></div>
<div rect="84,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #eee0d4">N</text></div>
<div rect="107,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #eee0d4">I</text></div>
<div rect="122,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #eee0d4">N</text></div>
<div rect="6,47,180,13"><text style="font-family: pixel8; text-align: center; color: #c4a16a">DẤU SOÁT BẢN</text></div>
</scene>
<script>
import { s3c_proof_cursor_add, s3c_proof_cursor_setup, s3c_proof_cursor_step } from "typo/s3c-proof-cursor";
function init() { s3c_proof_cursor_add(#g0); s3c_proof_cursor_add(#g1); s3c_proof_cursor_add(#g2); s3c_proof_cursor_add(#g3); s3c_proof_cursor_add(#g4); s3c_proof_cursor_setup(5300); }
function update(dt: time) { s3c_proof_cursor_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s3c-proof-cursor.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
