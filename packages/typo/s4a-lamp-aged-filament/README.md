# DÂY ĐÈN · typo/s4a-lamp-aged-filament

Chữ đèn nóng nhanh hơn nguội; tông sáng đi hai tốc độ với độ mờ thấp giữ khả năng đọc.

## API

`s4a_lamp_aged_filament_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_lamp_aged_filament_setup(basev, accentv, timev)` và `s4a_lamp_aged_filament_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #19100a"></div>
<div rect="12,5,28,2" style="background: #a1873c"></div>
<div rect="151,55,28,2" style="background: #a1873c"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #f5c85f">ỔN ĐỊNH SAU KHI BẬT</text></div>
<div rect="19,14,22,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #a1873c">D</text></div>
<div rect="41,14,22,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #a1873c">Â</text></div>
<div rect="63,14,22,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #a1873c">Y</text></div>
<div rect="107,14,22,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #a1873c">Đ</text></div>
<div rect="129,14,22,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #a1873c">È</text></div>
<div rect="151,14,22,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #a1873c">N</text></div>
</scene>
<script>
import { s4a_lamp_aged_filament_add, s4a_lamp_aged_filament_setup, s4a_lamp_aged_filament_step } from "typo/s4a-lamp-aged-filament";
function init() {
  s4a_lamp_aged_filament_add(#l0);
  s4a_lamp_aged_filament_add(#l1);
  s4a_lamp_aged_filament_add(#l2);
  s4a_lamp_aged_filament_add(#l3);
  s4a_lamp_aged_filament_add(#l4);
  s4a_lamp_aged_filament_add(#l5);
  s4a_lamp_aged_filament_setup(#a1873c, #fff0bc, 8560ms);
}
function update(dt: time) { s4a_lamp_aged_filament_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-lamp-aged-filament.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
