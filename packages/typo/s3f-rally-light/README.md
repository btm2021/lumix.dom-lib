# Nhịp highlight đối đáp
`typo/s3f-rally-light@0.1.0` · DOM Script 2.0

Một vệt sáng quét qua từ rồi dội ngược, vị trí chữ không đổi. Gọi `_add` cho từng chữ theo thứ tự đọc, tối đa 12 ô chữ. Giữ khoảng trống dịch chuyển quanh hộp.

## API
- `s3f_rally_light_add(e: el)`
- `s3f_rally_light_setup(period: time)`, 2.400–12.000 ms; mặc định 4.200 ms.
- `s3f_rally_light_step(dt: time)` mỗi khung.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #192830"></div><div rect="12,12,168,2" style="background: #80e2ed"></div><div rect="12,52,168,2" style="background: #80e2ed"></div><div rect="18,1,100,13"><text style="color: #80e2ed; font-family: pixel8; text-align: left">SIGNAL</text></div><div rect="146,1,34,13"><text style="color: #80e2ed; font-family: pixel8; text-align: left">LIVE</text></div><div rect="48,19,19,26"><text id="w0" max="30" style="color: #e8fcff; font-family: pixel16; text-align: center">R</text></div><div rect="67,19,19,26"><text id="w1" max="30" style="color: #e8fcff; font-family: pixel16; text-align: center">A</text></div><div rect="86,19,19,26"><text id="w2" max="30" style="color: #e8fcff; font-family: pixel16; text-align: center">L</text></div><div rect="105,19,19,26"><text id="w3" max="30" style="color: #e8fcff; font-family: pixel16; text-align: center">L</text></div><div rect="124,19,19,26"><text id="w4" max="30" style="color: #e8fcff; font-family: pixel16; text-align: center">Y</text></div>
</scene>
<script>
import { s3f_rally_light_add, s3f_rally_light_setup, s3f_rally_light_step } from "typo/s3f-rally-light";
function init() { s3f_rally_light_add(#w0); s3f_rally_light_add(#w1); s3f_rally_light_add(#w2); s3f_rally_light_add(#w3); s3f_rally_light_add(#w4); s3f_rally_light_setup(4200ms); }
function update(dt: time) { s3f_rally_light_step(dt); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/typo-s3f-rally-light.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
