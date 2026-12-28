# KHOÁ VAN · typo/s4a-valve-letters

Cứ hai chữ tạo một nấc van; chuyển động giật từng cấp sau khoảng dừng vừa phải.

## API

`s4a_valve_letters_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_valve_letters_setup(basev, accentv, timev)` và `s4a_valve_letters_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #150d13"></div>
<div rect="12,5,28,2" style="background: #a05a46"></div>
<div rect="151,55,28,2" style="background: #a05a46"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #f4a770">SIẾT THEO TỪNG CẤP</text></div>
<div rect="16,14,20,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #a05a46">K</text></div>
<div rect="36,14,20,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #a05a46">H</text></div>
<div rect="56,14,20,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #a05a46">O</text></div>
<div rect="76,14,20,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #a05a46">Á</text></div>
<div rect="116,14,20,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #a05a46">V</text></div>
<div rect="136,14,20,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #a05a46">A</text></div>
<div rect="156,14,20,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #a05a46">N</text></div>
</scene>
<script>
import { s4a_valve_letters_add, s4a_valve_letters_setup, s4a_valve_letters_step } from "typo/s4a-valve-letters";
function init() {
  s4a_valve_letters_add(#l0);
  s4a_valve_letters_add(#l1);
  s4a_valve_letters_add(#l2);
  s4a_valve_letters_add(#l3);
  s4a_valve_letters_add(#l4);
  s4a_valve_letters_add(#l5);
  s4a_valve_letters_add(#l6);
  s4a_valve_letters_setup(#a05a46, #fbe3a9, 6940ms);
}
function update(dt: time) { s4a_valve_letters_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-valve-letters.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
