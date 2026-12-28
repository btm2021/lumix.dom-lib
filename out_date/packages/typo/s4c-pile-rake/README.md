# Chữ chải nhung

`typo/s4c-pile-rake@0.1.0`

Một chiều chải làm tối các chữ phía trước, lượt quay về đổi màu ánh nhung ở các mốc.

## API và thiết lập

Đăng ký từng chữ bằng `s4c_pile_rake_add(e: el)` theo thứ tự đọc, tối đa 24 phần tử. Gọi `s4c_pile_rake_setup(tempo: int, depth: int)` sau khi đăng ký. Mỗi khung gọi `s4c_pile_rake_step(dt: time)`; mỗi hiệu ứng tự giữ gốc của từng chữ. Bố cục nên chừa ít nhất 10 px phía dọc và bốn px hai bên.

- `tempo`: Chu kỳ (ms), mặc định `6177` (từ `3200` đến `14000`).
- `depth`: Biên độ hiệu ứng, mặc định `6` (từ `2` đến `9`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #211610"></div>
<div rect="11,8,25,2" style="background: #d2a575"></div>
<div rect="156,8,25,2" style="background: #d2a575"></div>
<div rect="24,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #f6e4c9">N</text></div>
<div rect="39,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #f6e4c9">H</text></div>
<div rect="54,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #f6e4c9">U</text></div>
<div rect="69,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #f6e4c9">N</text></div>
<div rect="84,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #f6e4c9">G</text></div>
<div rect="107,15,16,26"><text id="g5" style="font-family: pixel16; text-align: center; color: #f6e4c9">C</text></div>
<div rect="122,15,16,26"><text id="g6" style="font-family: pixel16; text-align: center; color: #f6e4c9">H</text></div>
<div rect="137,15,16,26"><text id="g7" style="font-family: pixel16; text-align: center; color: #f6e4c9">Ả</text></div>
<div rect="152,15,16,26"><text id="g8" style="font-family: pixel16; text-align: center; color: #f6e4c9">I</text></div>
<div rect="4,47,184,13"><text style="font-family: pixel8; text-align: center; color: #d2a575">ÁNH NHUNG ĐẢO CHIỀU</text></div>
</scene>
<script>
import { s4c_pile_rake_add, s4c_pile_rake_setup, s4c_pile_rake_step } from "typo/s4c-pile-rake";
function init() { s4c_pile_rake_add(#g0); s4c_pile_rake_add(#g1); s4c_pile_rake_add(#g2); s4c_pile_rake_add(#g3); s4c_pile_rake_add(#g4); s4c_pile_rake_add(#g5); s4c_pile_rake_add(#g6); s4c_pile_rake_add(#g7); s4c_pile_rake_add(#g8); s4c_pile_rake_setup(6177, 6); }
function update(dt: time) { s4c_pile_rake_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s4c-pile-rake.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
