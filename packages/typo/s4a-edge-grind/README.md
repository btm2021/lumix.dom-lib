# MÀI MÉP · typo/s4a-edge-grind

Luồng mài tiến lệch: mép chữ dịch ngang khi tới vạch, phần còn lại không đổi độ cao.

## API

`s4a_edge_grind_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_edge_grind_setup(basev, accentv, timev)` và `s4a_edge_grind_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #081226"></div>
<div rect="12,5,28,2" style="background: #426989"></div>
<div rect="151,55,28,2" style="background: #426989"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #74c6fb">VÁT MỘT LẦN</text></div>
<div rect="19,14,22,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #426989">M</text></div>
<div rect="41,14,22,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #426989">À</text></div>
<div rect="63,14,22,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #426989">I</text></div>
<div rect="107,14,22,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #426989">M</text></div>
<div rect="129,14,22,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #426989">É</text></div>
<div rect="151,14,22,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #426989">P</text></div>
</scene>
<script>
import { s4a_edge_grind_add, s4a_edge_grind_setup, s4a_edge_grind_step } from "typo/s4a-edge-grind";
function init() {
  s4a_edge_grind_add(#l0);
  s4a_edge_grind_add(#l1);
  s4a_edge_grind_add(#l2);
  s4a_edge_grind_add(#l3);
  s4a_edge_grind_add(#l4);
  s4a_edge_grind_add(#l5);
  s4a_edge_grind_setup(#426989, #dbf3ff, 6400ms);
}
function update(dt: time) { s4a_edge_grind_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-edge-grind.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
