# Chữ mật độ nỉ

`typo/s4c-felt-density-mark@0.1.0`

Độ phủ nỉ nặng nhẹ thay đổi theo từng chữ trong cảm giác chải mềm, không làm chớp toàn màn.

## API và thiết lập

Đăng ký từng chữ bằng `s4c_felt_density_mark_add(e: el)` theo thứ tự đọc, tối đa 24 phần tử. Gọi `s4c_felt_density_mark_setup(tempo: int)` sau khi đăng ký. Mỗi khung gọi `s4c_felt_density_mark_step(dt: time)`; mỗi hiệu ứng tự giữ gốc của từng chữ. Bố cục nên chừa ít nhất 10 px phía dọc và bốn px hai bên.

- `tempo`: Chu kỳ (ms), mặc định `5570` (từ `3200` đến `14000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #181520"></div>
<div rect="11,8,22,2" style="background: #b3a0d0"></div>
<div rect="159,8,22,2" style="background: #b3a0d0"></div>
<div rect="54,15,16,26"><text id="g0" style="font-family: pixel16; text-align: center; color: #eee4fc">M</text></div>
<div rect="69,15,16,26"><text id="g1" style="font-family: pixel16; text-align: center; color: #eee4fc">Ặ</text></div>
<div rect="84,15,16,26"><text id="g2" style="font-family: pixel16; text-align: center; color: #eee4fc">T</text></div>
<div rect="107,15,16,26"><text id="g3" style="font-family: pixel16; text-align: center; color: #eee4fc">N</text></div>
<div rect="122,15,16,26"><text id="g4" style="font-family: pixel16; text-align: center; color: #eee4fc">Ỉ</text></div>
<div rect="4,47,184,13"><text style="font-family: pixel8; text-align: center; color: #b3a0d0">DÀY MẬT ĐỘ MỰC</text></div>
</scene>
<script>
import { s4c_felt_density_mark_add, s4c_felt_density_mark_setup, s4c_felt_density_mark_step } from "typo/s4c-felt-density-mark";
function init() { s4c_felt_density_mark_add(#g0); s4c_felt_density_mark_add(#g1); s4c_felt_density_mark_add(#g2); s4c_felt_density_mark_add(#g3); s4c_felt_density_mark_add(#g4); s4c_felt_density_mark_setup(5570); }
function update(dt: time) { s4c_felt_density_mark_step(dt); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/typo-s4c-felt-density-mark.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
