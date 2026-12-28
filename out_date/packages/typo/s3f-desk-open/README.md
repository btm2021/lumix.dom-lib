# Lên sóng trường quay
`typo/s3f-desk-open@0.1.0` · DOM Script 2.0

Nhãn mở từ hai rìa rồi nhập hàng, sáng theo cặp. Gọi `_add` cho từng chữ theo thứ tự đọc, tối đa 12 ô chữ. Giữ khoảng trống dịch chuyển quanh hộp.

## API
- `s3f_desk_open_add(e: el)`
- `s3f_desk_open_setup(period: time)`, 2.400–12.000 ms; mặc định 4.200 ms.
- `s3f_desk_open_step(dt: time)` mỗi khung.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #132335"></div><div rect="12,12,168,2" style="background: #84c9ff"></div><div rect="12,52,168,2" style="background: #84c9ff"></div><div rect="18,1,100,13"><text style="color: #84c9ff; font-family: pixel8; text-align: left">SIGNAL</text></div><div rect="146,1,34,13"><text style="color: #84c9ff; font-family: pixel8; text-align: left">LIVE</text></div><div rect="39,19,19,26"><text id="w0" max="30" style="color: #ffffff; font-family: pixel16; text-align: center">O</text></div><div rect="58,19,19,26"><text id="w1" max="30" style="color: #ffffff; font-family: pixel16; text-align: center">N</text></div><div rect="96,19,19,26"><text id="w3" max="30" style="color: #ffffff; font-family: pixel16; text-align: center">A</text></div><div rect="115,19,19,26"><text id="w4" max="30" style="color: #ffffff; font-family: pixel16; text-align: center">I</text></div><div rect="134,19,19,26"><text id="w5" max="30" style="color: #ffffff; font-family: pixel16; text-align: center">R</text></div>
</scene>
<script>
import { s3f_desk_open_add, s3f_desk_open_setup, s3f_desk_open_step } from "typo/s3f-desk-open";
function init() { s3f_desk_open_add(#w0); s3f_desk_open_add(#w1); s3f_desk_open_add(#w3); s3f_desk_open_add(#w4); s3f_desk_open_add(#w5); s3f_desk_open_setup(4200ms); }
function update(dt: time) { s3f_desk_open_step(dt); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/typo-s3f-desk-open.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
