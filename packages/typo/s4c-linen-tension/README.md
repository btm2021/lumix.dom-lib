# Chữ căng sợi lanh

`typo/s4c-linen-tension@0.1.0`

Lực kéo dồn vào những chữ giữa, mép hai đầu neo lại như mặt dệt đang căng.

## API và thiết lập

Đăng ký từng chữ bằng `s4c_linen_tension_add(e: el)` theo thứ tự đọc, tối đa 24 phần tử. Gọi `s4c_linen_tension_setup(tempo: int, depth: int)` sau khi đăng ký. Mỗi khung gọi `s4c_linen_tension_step(dt: time)`; mỗi hiệu ứng tự giữ gốc của từng chữ. Bố cục nên chừa ít nhất 10 px phía dọc và bốn px hai bên.

- `tempo`: Chu kỳ (ms), mặc định `5114` (từ `3200` đến `14000`).
- `depth`: Biên độ hiệu ứng, mặc định `6` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #171910"></div>
<div rect="11,8,28,2" style="background: #a4bb78"></div>
<div rect="153,8,28,2" style="background: #a4bb78"></div>
<div rect="39,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #ece7d2">S</text></div>
<div rect="54,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #ece7d2">Ợ</text></div>
<div rect="69,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #ece7d2">I</text></div>
<div rect="92,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #ece7d2">L</text></div>
<div rect="107,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #ece7d2">A</text></div>
<div rect="122,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #ece7d2">N</text></div>
<div rect="137,15,16,26"><text id="g6" style="font-family: pixel16; text-align: center; color: #ece7d2">H</text></div>
<div rect="4,47,184,13"><text style="font-family: pixel8; text-align: center; color: #a4bb78">MÉP NEO CĂNG</text></div>
</scene>
<script>
import { s4c_linen_tension_add, s4c_linen_tension_setup, s4c_linen_tension_step } from "typo/s4c-linen-tension";
function init() { s4c_linen_tension_add(#g0); s4c_linen_tension_add(#g1); s4c_linen_tension_add(#g2); s4c_linen_tension_add(#g3); s4c_linen_tension_add(#g4); s4c_linen_tension_add(#g5); s4c_linen_tension_add(#g6); s4c_linen_tension_setup(5114, 6); }
function update(dt: time) { s4c_linen_tension_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s4c-linen-tension.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
