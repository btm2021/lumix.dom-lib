# Đường chân chữ đan

`typo/s3c-quiet-baselines@0.1.0`

Chữ chẵn và lẻ luân phiên lên xuống, giữa chu kỳ có khoảng nghỉ thẳng hàng.

## API và thiết lập

- `s3c_quiet_baselines_add(e: el)`: đăng ký từng chữ hay từng từ theo thứ tự đọc (tối đa 24); lưu vị trí gốc.
- `s3c_quiet_baselines_setup(tempo: int, depthIn: int)`: khởi tạo chu kỳ và biên độ; gọi sau khi đã đăng ký hết.
- `s3c_quiet_baselines_step(dt: time)`: cập nhật trong `update`; mặc định dùng chữ tách phần tử để không cắt dấu.

- `tempo`: Chu kỳ (ms), mặc định `7400` (từ `3000` đến `12000`).
- `depth`: Biên độ (px hoặc mức nhấn), mặc định `5` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #1a1510"></div>
<div rect="12,8,42,2" style="background: #c19460"></div>
<div rect="138,8,42,2" style="background: #c19460"></div>
<div rect="54,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #f6e1b7">N</text></div>
<div rect="69,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #f6e1b7">É</text></div>
<div rect="84,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #f6e1b7">T</text></div>
<div rect="107,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #f6e1b7">I</text></div>
<div rect="122,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #f6e1b7">N</text></div>
<div rect="6,47,180,13"><text style="font-family: pixel8; text-align: center; color: #c19460">HAI ĐƯỜNG CHÂN</text></div>
</scene>
<script>
import { s3c_quiet_baselines_add, s3c_quiet_baselines_setup, s3c_quiet_baselines_step } from "typo/s3c-quiet-baselines";
function init() { s3c_quiet_baselines_add(#g0); s3c_quiet_baselines_add(#g1); s3c_quiet_baselines_add(#g2); s3c_quiet_baselines_add(#g3); s3c_quiet_baselines_add(#g4); s3c_quiet_baselines_setup(7400, 5); }
function update(dt: time) { s3c_quiet_baselines_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s3c-quiet-baselines.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
