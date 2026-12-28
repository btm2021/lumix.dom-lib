# Chữ vòng con thoi

`typo/s4c-shuttle-turning@0.1.0`

Mỗi chữ đi theo vòng ngang hẹp; hai nhóm ký tự đảo pha, không xoay glyph.

## API và thiết lập

Đăng ký từng chữ bằng `s4c_shuttle_turning_add(e: el)` theo thứ tự đọc, tối đa 24 phần tử. Gọi `s4c_shuttle_turning_setup(tempo: int, depth: int)` sau khi đăng ký. Mỗi khung gọi `s4c_shuttle_turning_step(dt: time)`; mỗi hiệu ứng tự giữ gốc của từng chữ. Bố cục nên chừa ít nhất 10 px phía dọc và bốn px hai bên.

- `tempo`: Chu kỳ (ms), mặc định `5721` (từ `3200` đến `14000`).
- `depth`: Biên độ hiệu ứng, mặc định `4` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #121c19"></div>
<div rect="11,8,31,2" style="background: #8db69f"></div>
<div rect="150,8,31,2" style="background: #8db69f"></div>
<div rect="39,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #e6eee1">C</text></div>
<div rect="54,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #e6eee1">O</text></div>
<div rect="69,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #e6eee1">N</text></div>
<div rect="92,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #e6eee1">T</text></div>
<div rect="107,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #e6eee1">H</text></div>
<div rect="122,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #e6eee1">O</text></div>
<div rect="137,15,16,26"><text id="g6" style="font-family: pixel16; text-align: center; color: #e6eee1">I</text></div>
<div rect="4,47,184,13"><text style="font-family: pixel8; text-align: center; color: #8db69f">VÒNG SỢI NGANG</text></div>
</scene>
<script>
import { s4c_shuttle_turning_add, s4c_shuttle_turning_setup, s4c_shuttle_turning_step } from "typo/s4c-shuttle-turning";
function init() { s4c_shuttle_turning_add(#g0); s4c_shuttle_turning_add(#g1); s4c_shuttle_turning_add(#g2); s4c_shuttle_turning_add(#g3); s4c_shuttle_turning_add(#g4); s4c_shuttle_turning_add(#g5); s4c_shuttle_turning_add(#g6); s4c_shuttle_turning_setup(5721, 4); }
function update(dt: time) { s4c_shuttle_turning_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s4c-shuttle-turning.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
