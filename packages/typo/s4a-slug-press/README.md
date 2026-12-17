# KẸP CHỮ · typo/s4a-slug-press

Chữ giữa bị nén theo nhịp giữ cóc rồi bật nhẹ; hai đầu giữ gần vạch thẳng để kiểm bố cục.

## API

`s4a_slug_press_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_slug_press_setup(basev, accentv, timev)` và `s4a_slug_press_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #0a0d23"></div>
<div rect="12,5,28,2" style="background: #664e98"></div>
<div rect="151,55,28,2" style="background: #664e98"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #b18cf2">VẾT KẸP LÙI</text></div>
<div rect="19,14,22,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #664e98">K</text></div>
<div rect="41,14,22,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #664e98">Ẹ</text></div>
<div rect="63,14,22,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #664e98">P</text></div>
<div rect="107,14,22,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #664e98">C</text></div>
<div rect="129,14,22,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #664e98">H</text></div>
<div rect="151,14,22,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #664e98">Ữ</text></div>
</scene>
<script>
import { s4a_slug_press_add, s4a_slug_press_setup, s4a_slug_press_step } from "typo/s4a-slug-press";
function init() {
  s4a_slug_press_add(#l0);
  s4a_slug_press_add(#l1);
  s4a_slug_press_add(#l2);
  s4a_slug_press_add(#l3);
  s4a_slug_press_add(#l4);
  s4a_slug_press_add(#l5);
  s4a_slug_press_setup(#664e98, #f3dcff, 8560ms);
}
function update(dt: time) { s4a_slug_press_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-slug-press.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
