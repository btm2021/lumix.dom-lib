# Chữ nút raffia

`typo/s4c-raffia-tab-latch@0.1.0`

Hai nhóm chốt lại tại góc nhỏ rồi nhả theo chiều đọc ngược, hình chữ không bị co méo.

## API và thiết lập

Đăng ký từng chữ bằng `s4c_raffia_tab_latch_add(e: el)` theo thứ tự đọc, tối đa 24 phần tử. Gọi `s4c_raffia_tab_latch_setup(tempo: int, depth: int)` sau khi đăng ký. Mỗi khung gọi `s4c_raffia_tab_latch_step(dt: time)`; mỗi hiệu ứng tự giữ gốc của từng chữ. Bố cục nên chừa ít nhất 10 px phía dọc và bốn px hai bên.

- `tempo`: Chu kỳ (ms), mặc định `4205` (từ `3200` đến `14000`).
- `depth`: Biên độ hiệu ứng, mặc định `4` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #121c19"></div>
<div rect="11,8,22,2" style="background: #8db69f"></div>
<div rect="159,8,22,2" style="background: #8db69f"></div>
<div rect="47,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #e6eee1">N</text></div>
<div rect="62,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #e6eee1">Ú</text></div>
<div rect="77,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #e6eee1">T</text></div>
<div rect="100,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #e6eee1">D</text></div>
<div rect="115,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #e6eee1">Ệ</text></div>
<div rect="130,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #e6eee1">T</text></div>
<div rect="4,47,184,13"><text style="font-family: pixel8; text-align: center; color: #8db69f">CHỐT THEO THỨ TỰ</text></div>
</scene>
<script>
import { s4c_raffia_tab_latch_add, s4c_raffia_tab_latch_setup, s4c_raffia_tab_latch_step } from "typo/s4c-raffia-tab-latch";
function init() { s4c_raffia_tab_latch_add(#g0); s4c_raffia_tab_latch_add(#g1); s4c_raffia_tab_latch_add(#g2); s4c_raffia_tab_latch_add(#g3); s4c_raffia_tab_latch_add(#g4); s4c_raffia_tab_latch_add(#g5); s4c_raffia_tab_latch_setup(4205, 4); }
function update(dt: time) { s4c_raffia_tab_latch_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s4c-raffia-tab-latch.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
