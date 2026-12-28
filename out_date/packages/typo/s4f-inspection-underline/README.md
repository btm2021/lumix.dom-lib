# Chữ điểm kiểm định
`typo/s4f-inspection-underline@0.1.0` · DOM Script 2.0

Tông sáng đi từ chữ này sang chữ kế; điểm được kiểm nằm yên. Gọi `_add` cho từng chữ theo thứ tự đọc, tối đa 12 ô chữ. Giữ khoảng trống dịch chuyển quanh hộp.

## API
- `s4f_inspection_underline_add(e: el)`
- `s4f_inspection_underline_setup(period: time)`, 2.400–12.000 ms; mặc định 4.200 ms.
- `s4f_inspection_underline_step(dt: time)` mỗi khung.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #132b25"></div><div rect="12,12,168,2" style="background: #83f0b9"></div><div rect="12,52,168,2" style="background: #83f0b9"></div><div rect="18,1,100,13"><text style="color: #83f0b9; font-family: pixel8; text-align: left">SIGNAL</text></div><div rect="146,1,34,13"><text style="color: #83f0b9; font-family: pixel8; text-align: left">LIVE</text></div><div rect="48,19,19,26"><text id="w0" max="30" style="color: #f0fff4; font-family: pixel16; text-align: center">C</text></div><div rect="67,19,19,26"><text id="w1" max="30" style="color: #f0fff4; font-family: pixel16; text-align: center">H</text></div><div rect="86,19,19,26"><text id="w2" max="30" style="color: #f0fff4; font-family: pixel16; text-align: center">E</text></div><div rect="105,19,19,26"><text id="w3" max="30" style="color: #f0fff4; font-family: pixel16; text-align: center">C</text></div><div rect="124,19,19,26"><text id="w4" max="30" style="color: #f0fff4; font-family: pixel16; text-align: center">K</text></div>
</scene>
<script>
import { s4f_inspection_underline_add, s4f_inspection_underline_setup, s4f_inspection_underline_step } from "typo/s4f-inspection-underline";
function init() { s4f_inspection_underline_add(#w0); s4f_inspection_underline_add(#w1); s4f_inspection_underline_add(#w2); s4f_inspection_underline_add(#w3); s4f_inspection_underline_add(#w4); s4f_inspection_underline_setup(4200ms); }
function update(dt: time) { s4f_inspection_underline_step(dt); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/typo-s4f-inspection-underline.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
