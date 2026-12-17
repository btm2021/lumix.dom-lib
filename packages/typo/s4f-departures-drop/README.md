# Dòng tàu khởi hành
`typo/s4f-departures-drop@0.1.0` · DOM Script 2.0

Các chữ hạ từ dòng trên xuống theo thứ tự gần bảng ga cổ. Gọi `_add` cho từng chữ theo thứ tự đọc, tối đa 12 ô chữ. Giữ khoảng trống dịch chuyển quanh hộp.

## API
- `s4f_departures_drop_add(e: el)`
- `s4f_departures_drop_setup(period: time)`, 2.400–12.000 ms; mặc định 4.200 ms.
- `s4f_departures_drop_step(dt: time)` mỗi khung.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #2c2018"></div><div rect="12,12,168,2" style="background: #ffc489"></div><div rect="12,52,168,2" style="background: #ffc489"></div><div rect="18,1,100,13"><text style="color: #ffc489; font-family: pixel8; text-align: left">SIGNAL</text></div><div rect="146,1,34,13"><text style="color: #ffc489; font-family: pixel8; text-align: left">LIVE</text></div><div rect="39,19,19,26"><text id="w0" max="30" style="color: #fff4e4; font-family: pixel16; text-align: center">D</text></div><div rect="58,19,19,26"><text id="w1" max="30" style="color: #fff4e4; font-family: pixel16; text-align: center">E</text></div><div rect="77,19,19,26"><text id="w2" max="30" style="color: #fff4e4; font-family: pixel16; text-align: center">P</text></div><div rect="96,19,19,26"><text id="w3" max="30" style="color: #fff4e4; font-family: pixel16; text-align: center">A</text></div><div rect="115,19,19,26"><text id="w4" max="30" style="color: #fff4e4; font-family: pixel16; text-align: center">R</text></div><div rect="134,19,19,26"><text id="w5" max="30" style="color: #fff4e4; font-family: pixel16; text-align: center">T</text></div>
</scene>
<script>
import { s4f_departures_drop_add, s4f_departures_drop_setup, s4f_departures_drop_step } from "typo/s4f-departures-drop";
function init() { s4f_departures_drop_add(#w0); s4f_departures_drop_add(#w1); s4f_departures_drop_add(#w2); s4f_departures_drop_add(#w3); s4f_departures_drop_add(#w4); s4f_departures_drop_add(#w5); s4f_departures_drop_setup(4200ms); }
function update(dt: time) { s4f_departures_drop_step(dt); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/typo-s4f-departures-drop.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
