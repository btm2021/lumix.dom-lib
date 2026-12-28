# Chữ theo bậc trao giải
`typo/s3f-podium-type@0.1.0` · DOM Script 2.0

Ba chữ giữa lên bục cao hơn, hai phía chạm vị trí muộn hơn. Gọi `_add` cho từng chữ theo thứ tự đọc, tối đa 12 ô chữ. Giữ khoảng trống dịch chuyển quanh hộp.

## API
- `s3f_podium_type_add(e: el)`
- `s3f_podium_type_setup(period: time)`, 2.400–12.000 ms; mặc định 4.200 ms.
- `s3f_podium_type_step(dt: time)` mỗi khung.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #282018"></div><div rect="12,12,168,2" style="background: #ffca7a"></div><div rect="12,52,168,2" style="background: #ffca7a"></div><div rect="18,1,100,13"><text style="color: #ffca7a; font-family: pixel8; text-align: left">SIGNAL</text></div><div rect="146,1,34,13"><text style="color: #ffca7a; font-family: pixel8; text-align: left">LIVE</text></div><div rect="48,19,19,26"><text id="w0" max="30" style="color: #fff6de; font-family: pixel16; text-align: center">M</text></div><div rect="67,19,19,26"><text id="w1" max="30" style="color: #fff6de; font-family: pixel16; text-align: center">E</text></div><div rect="86,19,19,26"><text id="w2" max="30" style="color: #fff6de; font-family: pixel16; text-align: center">D</text></div><div rect="105,19,19,26"><text id="w3" max="30" style="color: #fff6de; font-family: pixel16; text-align: center">A</text></div><div rect="124,19,19,26"><text id="w4" max="30" style="color: #fff6de; font-family: pixel16; text-align: center">L</text></div>
</scene>
<script>
import { s3f_podium_type_add, s3f_podium_type_setup, s3f_podium_type_step } from "typo/s3f-podium-type";
function init() { s3f_podium_type_add(#w0); s3f_podium_type_add(#w1); s3f_podium_type_add(#w2); s3f_podium_type_add(#w3); s3f_podium_type_add(#w4); s3f_podium_type_setup(4200ms); }
function update(dt: time) { s3f_podium_type_step(dt); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/typo-s3f-podium-type.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
