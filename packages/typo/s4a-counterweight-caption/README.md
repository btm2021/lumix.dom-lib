# ĐỐI TRỌNG · typo/s4a-counterweight-caption

Hai nửa nâng hạ đối kháng; sát tâm ít dịch hơn mép để giữ đọc đúng dòng.

## API

`s4a_counterweight_caption_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_counterweight_caption_setup(basev, accentv, timev)` và `s4a_counterweight_caption_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #051812"></div>
<div rect="12,5,28,2" style="background: #498c6a"></div>
<div rect="151,55,28,2" style="background: #498c6a"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #78dfb5">GIỮ CÂN HAI ĐẦU</text></div>
<div rect="15,14,18,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #498c6a">Đ</text></div>
<div rect="33,14,18,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #498c6a">Ố</text></div>
<div rect="51,14,18,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #498c6a">I</text></div>
<div rect="87,14,18,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #498c6a">T</text></div>
<div rect="105,14,18,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #498c6a">R</text></div>
<div rect="123,14,18,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #498c6a">Ọ</text></div>
<div rect="141,14,18,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #498c6a">N</text></div>
<div rect="159,14,18,26"><text id="l7" style="font-family: pixel16; text-align: center; color: #498c6a">G</text></div>
</scene>
<script>
import { s4a_counterweight_caption_add, s4a_counterweight_caption_setup, s4a_counterweight_caption_step } from "typo/s4a-counterweight-caption";
function init() {
  s4a_counterweight_caption_add(#l0);
  s4a_counterweight_caption_add(#l1);
  s4a_counterweight_caption_add(#l2);
  s4a_counterweight_caption_add(#l3);
  s4a_counterweight_caption_add(#l4);
  s4a_counterweight_caption_add(#l5);
  s4a_counterweight_caption_add(#l6);
  s4a_counterweight_caption_add(#l7);
  s4a_counterweight_caption_setup(#498c6a, #dcffcc, 7480ms);
}
function update(dt: time) { s4a_counterweight_caption_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-counterweight-caption.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
