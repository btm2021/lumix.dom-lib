# XƯỚC MỜ · typo/s4a-brushed-light

Vùng chữ sáng rộng khoảng ba ký tự, giảm dần hai phía mô phỏng ánh trên nhôm xước.

## API

`s4a_brushed_light_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_brushed_light_setup(basev, accentv, timev)` và `s4a_brushed_light_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #051812"></div>
<div rect="12,5,28,2" style="background: #498c6a"></div>
<div rect="151,55,28,2" style="background: #498c6a"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #78dfb5">ÁNH TRƯỢT MẶT KIM</text></div>
<div rect="19,14,22,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #498c6a">X</text></div>
<div rect="41,14,22,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #498c6a">Ư</text></div>
<div rect="63,14,22,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #498c6a">Ớ</text></div>
<div rect="85,14,22,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #498c6a">C</text></div>
<div rect="129,14,22,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #498c6a">M</text></div>
<div rect="151,14,22,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #498c6a">Ờ</text></div>
</scene>
<script>
import { s4a_brushed_light_add, s4a_brushed_light_setup, s4a_brushed_light_step } from "typo/s4a-brushed-light";
function init() {
  s4a_brushed_light_add(#l0);
  s4a_brushed_light_add(#l1);
  s4a_brushed_light_add(#l2);
  s4a_brushed_light_add(#l3);
  s4a_brushed_light_add(#l4);
  s4a_brushed_light_add(#l5);
  s4a_brushed_light_setup(#498c6a, #dcffcc, 7480ms);
}
function update(dt: time) { s4a_brushed_light_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-brushed-light.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
