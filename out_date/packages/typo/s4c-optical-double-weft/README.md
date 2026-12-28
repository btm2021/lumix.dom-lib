# Chữ quang hai sợi ngang

`typo/s4c-optical-double-weft@0.1.0`

Hai nếp ngang chuyển khác tốc độ, độ chênh tạo vệt lượn thay vì dời toàn dòng.

## API và thiết lập

Đăng ký từng chữ bằng `s4c_optical_double_weft_add(e: el)` theo thứ tự đọc, tối đa 24 phần tử. Gọi `s4c_optical_double_weft_setup(tempo: int, depth: int)` sau khi đăng ký. Mỗi khung gọi `s4c_optical_double_weft_step(dt: time)`; mỗi hiệu ứng tự giữ gốc của từng chữ. Bố cục nên chừa ít nhất 10 px phía dọc và bốn px hai bên.

- `tempo`: Chu kỳ (ms), mặc định `4812` (từ `3200` đến `14000`).
- `depth`: Biên độ hiệu ứng, mặc định `5` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #181520"></div>
<div rect="11,8,25,2" style="background: #b3a0d0"></div>
<div rect="156,8,25,2" style="background: #b3a0d0"></div>
<div rect="47,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #eee4fc">H</text></div>
<div rect="62,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #eee4fc">A</text></div>
<div rect="77,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #eee4fc">I</text></div>
<div rect="100,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #eee4fc">S</text></div>
<div rect="115,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #eee4fc">Ợ</text></div>
<div rect="130,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #eee4fc">I</text></div>
<div rect="4,47,184,13"><text style="font-family: pixel8; text-align: center; color: #b3a0d0">NẾP QUANG KÉP</text></div>
</scene>
<script>
import { s4c_optical_double_weft_add, s4c_optical_double_weft_setup, s4c_optical_double_weft_step } from "typo/s4c-optical-double-weft";
function init() { s4c_optical_double_weft_add(#g0); s4c_optical_double_weft_add(#g1); s4c_optical_double_weft_add(#g2); s4c_optical_double_weft_add(#g3); s4c_optical_double_weft_add(#g4); s4c_optical_double_weft_add(#g5); s4c_optical_double_weft_setup(4812, 5); }
function update(dt: time) { s4c_optical_double_weft_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s4c-optical-double-weft.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
