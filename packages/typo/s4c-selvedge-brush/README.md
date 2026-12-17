# Chữ mép vải chải

`typo/s4c-selvedge-brush@0.1.0`

Chữ ở mép mờ nhẹ; khi đường gân đi qua thì mực trong tích tụ độ sáng mà không đổi vị trí.

## API và thiết lập

Đăng ký từng chữ bằng `s4c_selvedge_brush_add(e: el)` theo thứ tự đọc, tối đa 24 phần tử. Gọi `s4c_selvedge_brush_setup(tempo: int, depth: int)` sau khi đăng ký. Mỗi khung gọi `s4c_selvedge_brush_step(dt: time)`; mỗi hiệu ứng tự giữ gốc của từng chữ. Bố cục nên chừa ít nhất 10 px phía dọc và bốn px hai bên.

- `tempo`: Chu kỳ (ms), mặc định `8149` (từ `3200` đến `14000`).
- `depth`: Biên độ hiệu ứng, mặc định `5` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #101722"></div>
<div rect="11,8,28,2" style="background: #80accc"></div>
<div rect="153,8,28,2" style="background: #80accc"></div>
<div rect="47,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #e1edf1">M</text></div>
<div rect="62,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #e1edf1">É</text></div>
<div rect="77,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #e1edf1">P</text></div>
<div rect="100,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #e1edf1">V</text></div>
<div rect="115,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #e1edf1">Ả</text></div>
<div rect="130,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #e1edf1">I</text></div>
<div rect="4,47,184,13"><text style="font-family: pixel8; text-align: center; color: #80accc">CHẢI MỰC MÉP</text></div>
</scene>
<script>
import { s4c_selvedge_brush_add, s4c_selvedge_brush_setup, s4c_selvedge_brush_step } from "typo/s4c-selvedge-brush";
function init() { s4c_selvedge_brush_add(#g0); s4c_selvedge_brush_add(#g1); s4c_selvedge_brush_add(#g2); s4c_selvedge_brush_add(#g3); s4c_selvedge_brush_add(#g4); s4c_selvedge_brush_add(#g5); s4c_selvedge_brush_setup(8149, 5); }
function update(dt: time) { s4c_selvedge_brush_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s4c-selvedge-brush.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
