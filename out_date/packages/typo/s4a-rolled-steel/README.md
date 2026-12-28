# THÉP CUỘN · typo/s4a-rolled-steel

Mỗi chữ nhận nếp ép ở một thời điểm, di chuyển xuống rồi nhả đúng vị trí.

## API

`s4a_rolled_steel_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_rolled_steel_setup(basev, accentv, timev)` và `s4a_rolled_steel_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #081226"></div>
<div rect="12,5,28,2" style="background: #426989"></div>
<div rect="151,55,28,2" style="background: #426989"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #74c6fb">VỆT CÁN ĐẦU TIÊN</text></div>
<div rect="15,14,18,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #426989">T</text></div>
<div rect="33,14,18,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #426989">H</text></div>
<div rect="51,14,18,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #426989">É</text></div>
<div rect="69,14,18,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #426989">P</text></div>
<div rect="105,14,18,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #426989">C</text></div>
<div rect="123,14,18,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #426989">U</text></div>
<div rect="141,14,18,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #426989">Ộ</text></div>
<div rect="159,14,18,26"><text id="l7" style="font-family: pixel16; text-align: center; color: #426989">N</text></div>
</scene>
<script>
import { s4a_rolled_steel_add, s4a_rolled_steel_setup, s4a_rolled_steel_step } from "typo/s4a-rolled-steel";
function init() {
  s4a_rolled_steel_add(#l0);
  s4a_rolled_steel_add(#l1);
  s4a_rolled_steel_add(#l2);
  s4a_rolled_steel_add(#l3);
  s4a_rolled_steel_add(#l4);
  s4a_rolled_steel_add(#l5);
  s4a_rolled_steel_add(#l6);
  s4a_rolled_steel_add(#l7);
  s4a_rolled_steel_setup(#426989, #dbf3ff, 6400ms);
}
function update(dt: time) { s4a_rolled_steel_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-rolled-steel.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
