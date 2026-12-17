# MÁ PHANH · typo/s4a-brake-shoes

Chữ tiến từ hai phía, độ dời bình phương thấp dần khi áp gần vạch dừng.

## API

`s4a_brake_shoes_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_brake_shoes_setup(basev, accentv, timev)` và `s4a_brake_shoes_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #180910"></div>
<div rect="12,5,28,2" style="background: #ad5149"></div>
<div rect="151,55,28,2" style="background: #ad5149"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #ec835d">GIẢM DẦN TỚI MỐC</text></div>
<div rect="16,14,20,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ad5149">M</text></div>
<div rect="36,14,20,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ad5149">Á</text></div>
<div rect="76,14,20,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ad5149">P</text></div>
<div rect="96,14,20,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ad5149">H</text></div>
<div rect="116,14,20,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ad5149">A</text></div>
<div rect="136,14,20,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ad5149">N</text></div>
<div rect="156,14,20,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #ad5149">H</text></div>
</scene>
<script>
import { s4a_brake_shoes_add, s4a_brake_shoes_setup, s4a_brake_shoes_step } from "typo/s4a-brake-shoes";
function init() {
  s4a_brake_shoes_add(#l0);
  s4a_brake_shoes_add(#l1);
  s4a_brake_shoes_add(#l2);
  s4a_brake_shoes_add(#l3);
  s4a_brake_shoes_add(#l4);
  s4a_brake_shoes_add(#l5);
  s4a_brake_shoes_add(#l6);
  s4a_brake_shoes_setup(#ad5149, #ffdbbf, 8020ms);
}
function update(dt: time) { s4a_brake_shoes_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-brake-shoes.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
