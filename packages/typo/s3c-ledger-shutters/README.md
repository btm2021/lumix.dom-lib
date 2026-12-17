# Cửa chớp sổ cái

`typo/s3c-ledger-shutters@0.1.0`

Hai nhóm ký tự chẵn lẻ đổi mực đối pha, giữ chữ luôn đọc được; không nhấp toàn dòng.

## API và thiết lập

- `s3c_ledger_shutters_add(e: el)`: đăng ký từng chữ hay từng từ theo thứ tự đọc (tối đa 24); lưu vị trí gốc.
- `s3c_ledger_shutters_setup(tempo: int, depthIn: int)`: khởi tạo chu kỳ và biên độ; gọi sau khi đã đăng ký hết.
- `s3c_ledger_shutters_step(dt: time)`: cập nhật trong `update`; mặc định dùng chữ tách phần tử để không cắt dấu.

- `tempo`: Chu kỳ (ms), mặc định `6700` (từ `3000` đến `12000`).
- `depth`: Biên độ (px hoặc mức nhấn), mặc định `4` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #101715"></div>
<div rect="12,8,42,2" style="background: #9fb681"></div>
<div rect="138,8,42,2" style="background: #9fb681"></div>
<div rect="54,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #e0e8d8">S</text></div>
<div rect="69,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #e0e8d8">Ổ</text></div>
<div rect="92,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #e0e8d8">C</text></div>
<div rect="107,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #e0e8d8">Á</text></div>
<div rect="122,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #e0e8d8">I</text></div>
<div rect="6,47,180,13"><text style="font-family: pixel8; text-align: center; color: #9fb681">NHỊP MỰC CHẴN LẺ</text></div>
</scene>
<script>
import { s3c_ledger_shutters_add, s3c_ledger_shutters_setup, s3c_ledger_shutters_step } from "typo/s3c-ledger-shutters";
function init() { s3c_ledger_shutters_add(#g0); s3c_ledger_shutters_add(#g1); s3c_ledger_shutters_add(#g2); s3c_ledger_shutters_add(#g3); s3c_ledger_shutters_add(#g4); s3c_ledger_shutters_setup(6700, 4); }
function update(dt: time) { s3c_ledger_shutters_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s3c-ledger-shutters.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
