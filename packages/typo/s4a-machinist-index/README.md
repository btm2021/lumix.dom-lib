# VẠCH CHUẨN · typo/s4a-machinist-index

Dấu chuẩn tiến từng phân đoạn; điểm nằm cùng phân đoạn nâng lên theo thứ tự trái/phải.

## API

`s4a_machinist_index_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_machinist_index_setup(basev, accentv, timev)` và `s4a_machinist_index_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #051812"></div>
<div rect="12,5,28,2" style="background: #498c6a"></div>
<div rect="151,55,28,2" style="background: #498c6a"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #78dfb5">NHÍCH MỘT KHOẢNG</text></div>
<div rect="16,14,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #498c6a">V</text></div>
<div rect="32,14,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #498c6a">Ạ</text></div>
<div rect="48,14,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #498c6a">C</text></div>
<div rect="64,14,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #498c6a">H</text></div>
<div rect="96,14,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #498c6a">C</text></div>
<div rect="112,14,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #498c6a">H</text></div>
<div rect="128,14,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #498c6a">U</text></div>
<div rect="144,14,16,26"><text id="l7" style="font-family: pixel16; text-align: center; color: #498c6a">Ẩ</text></div>
<div rect="160,14,16,26"><text id="l8" style="font-family: pixel16; text-align: center; color: #498c6a">N</text></div>
</scene>
<script>
import { s4a_machinist_index_add, s4a_machinist_index_setup, s4a_machinist_index_step } from "typo/s4a-machinist-index";
function init() {
  s4a_machinist_index_add(#l0);
  s4a_machinist_index_add(#l1);
  s4a_machinist_index_add(#l2);
  s4a_machinist_index_add(#l3);
  s4a_machinist_index_add(#l4);
  s4a_machinist_index_add(#l5);
  s4a_machinist_index_add(#l6);
  s4a_machinist_index_add(#l7);
  s4a_machinist_index_add(#l8);
  s4a_machinist_index_setup(#498c6a, #dcffcc, 8020ms);
}
function update(dt: time) { s4a_machinist_index_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-machinist-index.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
