# Dòng chuẩn tĩnh không
`typo/s4f-clearance-highline@0.1.0` · DOM Script 2.0

Chữ nhấc lên đôi chút tại điểm kiểm tra, không nhấp nháy cả dòng. Gọi `_add` cho từng chữ theo thứ tự đọc, tối đa 12 ô chữ. Giữ khoảng trống dịch chuyển quanh hộp.

## API
- `s4f_clearance_highline_add(e: el)`
- `s4f_clearance_highline_setup(period: time)`, 2.400–12.000 ms; mặc định 4.200 ms.
- `s4f_clearance_highline_step(dt: time)` mỗi khung.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #25201a"></div><div rect="12,12,168,2" style="background: #ffd095"></div><div rect="12,52,168,2" style="background: #ffd095"></div><div rect="18,1,100,13"><text style="color: #ffd095; font-family: pixel8; text-align: left">SIGNAL</text></div><div rect="146,1,34,13"><text style="color: #ffd095; font-family: pixel8; text-align: left">LIVE</text></div><div rect="48,19,19,26"><text id="w0" max="30" style="color: #fff3db; font-family: pixel16; text-align: center">C</text></div><div rect="67,19,19,26"><text id="w1" max="30" style="color: #fff3db; font-family: pixel16; text-align: center">L</text></div><div rect="86,19,19,26"><text id="w2" max="30" style="color: #fff3db; font-family: pixel16; text-align: center">E</text></div><div rect="105,19,19,26"><text id="w3" max="30" style="color: #fff3db; font-family: pixel16; text-align: center">A</text></div><div rect="124,19,19,26"><text id="w4" max="30" style="color: #fff3db; font-family: pixel16; text-align: center">R</text></div>
</scene>
<script>
import { s4f_clearance_highline_add, s4f_clearance_highline_setup, s4f_clearance_highline_step } from "typo/s4f-clearance-highline";
function init() { s4f_clearance_highline_add(#w0); s4f_clearance_highline_add(#w1); s4f_clearance_highline_add(#w2); s4f_clearance_highline_add(#w3); s4f_clearance_highline_add(#w4); s4f_clearance_highline_setup(4200ms); }
function update(dt: time) { s4f_clearance_highline_step(dt); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/typo-s4f-clearance-highline.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
