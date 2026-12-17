# Chữ dệt jacquard

`typo/s4c-jacquard-register@0.1.0`

Các ô jacquard luân phiên chìm/nổi, dịch từng cụm nhỏ trên đường chữ.

## API và thiết lập

Đăng ký từng chữ bằng `s4c_jacquard_register_add(e: el)` theo thứ tự đọc, tối đa 24 phần tử. Gọi `s4c_jacquard_register_setup(tempo: int, depth: int)` sau khi đăng ký. Mỗi khung gọi `s4c_jacquard_register_step(dt: time)`; mỗi hiệu ứng tự giữ gốc của từng chữ. Bố cục nên chừa ít nhất 10 px phía dọc và bốn px hai bên.

- `tempo`: Chu kỳ (ms), mặc định `4356` (từ `3200` đến `14000`).
- `depth`: Biên độ hiệu ứng, mặc định `6` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #171910"></div>
<div rect="11,8,31,2" style="background: #a4bb78"></div>
<div rect="150,8,31,2" style="background: #a4bb78"></div>
<div rect="36,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #ece7d2">J</text></div>
<div rect="51,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #ece7d2">A</text></div>
<div rect="66,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #ece7d2">C</text></div>
<div rect="81,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #ece7d2">Q</text></div>
<div rect="96,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #ece7d2">U</text></div>
<div rect="111,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #ece7d2">A</text></div>
<div rect="126,15,16,26"><text id="g6" style="font-family: pixel16; text-align: center; color: #ece7d2">R</text></div>
<div rect="141,15,16,26"><text id="g7" style="font-family: pixel16; text-align: center; color: #ece7d2">D</text></div>
<div rect="4,47,184,13"><text style="font-family: pixel8; text-align: center; color: #a4bb78">BA MỨC TƯƠNG PHẢN</text></div>
</scene>
<script>
import { s4c_jacquard_register_add, s4c_jacquard_register_setup, s4c_jacquard_register_step } from "typo/s4c-jacquard-register";
function init() { s4c_jacquard_register_add(#g0); s4c_jacquard_register_add(#g1); s4c_jacquard_register_add(#g2); s4c_jacquard_register_add(#g3); s4c_jacquard_register_add(#g4); s4c_jacquard_register_add(#g5); s4c_jacquard_register_add(#g6); s4c_jacquard_register_add(#g7); s4c_jacquard_register_setup(4356, 6); }
function update(dt: time) { s4c_jacquard_register_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s4c-jacquard-register.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
