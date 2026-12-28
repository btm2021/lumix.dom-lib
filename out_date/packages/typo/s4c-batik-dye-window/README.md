# Chữ loang màu batik

`typo/s4c-batik-dye-window@0.1.0`

Màu chàm chuyển qua từng cụm ký tự, vùng nhuộm cạnh mảnh và vẫn đọc được trọn dòng.

## API và thiết lập

Đăng ký từng chữ bằng `s4c_batik_dye_window_add(e: el)` theo thứ tự đọc, tối đa 24 phần tử. Gọi `s4c_batik_dye_window_setup(tempo: int)` sau khi đăng ký. Mỗi khung gọi `s4c_batik_dye_window_step(dt: time)`; mỗi hiệu ứng tự giữ gốc của từng chữ. Bố cục nên chừa ít nhất 10 px phía dọc và bốn px hai bên.

- `tempo`: Chu kỳ (ms), mặc định `3900` (từ `3200` đến `14000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #1d1219"></div>
<div rect="11,8,22,2" style="background: #c99181"></div>
<div rect="159,8,22,2" style="background: #c99181"></div>
<div rect="58,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #f2e3d7">B</text></div>
<div rect="73,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #f2e3d7">A</text></div>
<div rect="88,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #f2e3d7">T</text></div>
<div rect="103,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #f2e3d7">I</text></div>
<div rect="118,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #f2e3d7">K</text></div>
<div rect="4,47,184,13"><text style="font-family: pixel8; text-align: center; color: #c99181">NHUỘM CHÀM</text></div>
</scene>
<script>
import { s4c_batik_dye_window_add, s4c_batik_dye_window_setup, s4c_batik_dye_window_step } from "typo/s4c-batik-dye-window";
function init() { s4c_batik_dye_window_add(#g0); s4c_batik_dye_window_add(#g1); s4c_batik_dye_window_add(#g2); s4c_batik_dye_window_add(#g3); s4c_batik_dye_window_add(#g4); s4c_batik_dye_window_setup(3900); }
function update(dt: time) { s4c_batik_dye_window_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s4c-batik-dye-window.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
