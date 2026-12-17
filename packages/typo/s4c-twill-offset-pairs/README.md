# Chữ chéo đôi twill

`typo/s4c-twill-offset-pairs@0.1.0`

Hai chữ cạnh nhau dịch rất nhỏ theo chiều ngược nhau, trả lại khoảng chữ theo hai bậc.

## API và thiết lập

Đăng ký từng chữ bằng `s4c_twill_offset_pairs_add(e: el)` theo thứ tự đọc, tối đa 24 phần tử. Gọi `s4c_twill_offset_pairs_setup(tempo: int, depth: int)` sau khi đăng ký. Mỗi khung gọi `s4c_twill_offset_pairs_step(dt: time)`; mỗi hiệu ứng tự giữ gốc của từng chữ. Bố cục nên chừa ít nhất 10 px phía dọc và bốn px hai bên.

- `tempo`: Chu kỳ (ms), mặc định `6784` (từ `3200` đến `14000`).
- `depth`: Biên độ hiệu ứng, mặc định `4` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #1d1219"></div>
<div rect="11,8,28,2" style="background: #c99181"></div>
<div rect="153,8,28,2" style="background: #c99181"></div>
<div rect="39,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #f2e3d7">C</text></div>
<div rect="54,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #f2e3d7">H</text></div>
<div rect="69,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #f2e3d7">É</text></div>
<div rect="84,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #f2e3d7">O</text></div>
<div rect="107,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #f2e3d7">Đ</text></div>
<div rect="122,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #f2e3d7">Ô</text></div>
<div rect="137,15,16,26"><text id="g6" style="font-family: pixel16; text-align: center; color: #f2e3d7">I</text></div>
<div rect="4,47,184,13"><text style="font-family: pixel8; text-align: center; color: #c99181">TRẢ KHOẢNG HAI BẬC</text></div>
</scene>
<script>
import { s4c_twill_offset_pairs_add, s4c_twill_offset_pairs_setup, s4c_twill_offset_pairs_step } from "typo/s4c-twill-offset-pairs";
function init() { s4c_twill_offset_pairs_add(#g0); s4c_twill_offset_pairs_add(#g1); s4c_twill_offset_pairs_add(#g2); s4c_twill_offset_pairs_add(#g3); s4c_twill_offset_pairs_add(#g4); s4c_twill_offset_pairs_add(#g5); s4c_twill_offset_pairs_add(#g6); s4c_twill_offset_pairs_setup(6784, 4); }
function update(dt: time) { s4c_twill_offset_pairs_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s4c-twill-offset-pairs.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
