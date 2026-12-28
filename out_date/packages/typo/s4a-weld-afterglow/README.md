# ĐƯỜNG HÀN · typo/s4a-weld-afterglow

Vệt sáng tới mối hàn rồi giảm nhiệt trên các chữ đã đi qua. Không làm chớp cả dòng.

## API

`s4a_weld_afterglow_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_weld_afterglow_setup(basev, accentv, timev)` và `s4a_weld_afterglow_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #150d13"></div>
<div rect="12,5,28,2" style="background: #a05a46"></div>
<div rect="151,55,28,2" style="background: #a05a46"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #f4a770">HỒ QUANG ĐI QUA</text></div>
<div rect="15,14,18,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #a05a46">Đ</text></div>
<div rect="33,14,18,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #a05a46">Ư</text></div>
<div rect="51,14,18,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #a05a46">Ờ</text></div>
<div rect="69,14,18,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #a05a46">N</text></div>
<div rect="87,14,18,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #a05a46">G</text></div>
<div rect="123,14,18,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #a05a46">H</text></div>
<div rect="141,14,18,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #a05a46">À</text></div>
<div rect="159,14,18,26"><text id="l7" style="font-family: pixel16; text-align: center; color: #a05a46">N</text></div>
</scene>
<script>
import { s4a_weld_afterglow_add, s4a_weld_afterglow_setup, s4a_weld_afterglow_step } from "typo/s4a-weld-afterglow";
function init() {
  s4a_weld_afterglow_add(#l0);
  s4a_weld_afterglow_add(#l1);
  s4a_weld_afterglow_add(#l2);
  s4a_weld_afterglow_add(#l3);
  s4a_weld_afterglow_add(#l4);
  s4a_weld_afterglow_add(#l5);
  s4a_weld_afterglow_add(#l6);
  s4a_weld_afterglow_add(#l7);
  s4a_weld_afterglow_setup(#a05a46, #fbe3a9, 6940ms);
}
function update(dt: time) { s4a_weld_afterglow_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-weld-afterglow.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
