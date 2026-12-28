# Chữ mép gấm chuyển nhịp

`typo/s4c-brocade-flying-end@0.1.0`

Hai chữ tận đầu của hàng lên xuống kín đáo, phần giữa neo lại làm văn bản dễ đọc.

## API và thiết lập

Đăng ký từng chữ bằng `s4c_brocade_flying_end_add(e: el)` theo thứ tự đọc, tối đa 24 phần tử. Gọi `s4c_brocade_flying_end_setup(tempo: int, depth: int)` sau khi đăng ký. Mỗi khung gọi `s4c_brocade_flying_end_step(dt: time)`; mỗi hiệu ứng tự giữ gốc của từng chữ. Bố cục nên chừa ít nhất 10 px phía dọc và bốn px hai bên.

- `tempo`: Chu kỳ (ms), mặc định `7391` (từ `3200` đến `14000`).
- `depth`: Biên độ hiệu ứng, mặc định `5` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #101722"></div>
<div rect="11,8,31,2" style="background: #80accc"></div>
<div rect="150,8,31,2" style="background: #80accc"></div>
<div rect="47,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #e1edf1">M</text></div>
<div rect="62,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #e1edf1">É</text></div>
<div rect="77,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #e1edf1">P</text></div>
<div rect="100,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #e1edf1">G</text></div>
<div rect="115,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #e1edf1">Ấ</text></div>
<div rect="130,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #e1edf1">M</text></div>
<div rect="4,47,184,13"><text style="font-family: pixel8; text-align: center; color: #80accc">GIỮ SƯỜN GIỮA</text></div>
</scene>
<script>
import { s4c_brocade_flying_end_add, s4c_brocade_flying_end_setup, s4c_brocade_flying_end_step } from "typo/s4c-brocade-flying-end";
function init() { s4c_brocade_flying_end_add(#g0); s4c_brocade_flying_end_add(#g1); s4c_brocade_flying_end_add(#g2); s4c_brocade_flying_end_add(#g3); s4c_brocade_flying_end_add(#g4); s4c_brocade_flying_end_add(#g5); s4c_brocade_flying_end_setup(7391, 5); }
function update(dt: time) { s4c_brocade_flying_end_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s4c-brocade-flying-end.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
