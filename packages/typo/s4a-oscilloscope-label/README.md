# DẤU SÓNG · typo/s4a-oscilloscope-label

Hai sóng cộng lại trên đường cơ sở chữ, biên độ được giữ nhỏ để không đè tầng phụ.

## API

`s4a_oscilloscope_label_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_oscilloscope_label_setup(basev, accentv, timev)` và `s4a_oscilloscope_label_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #0a0d23"></div>
<div rect="12,5,28,2" style="background: #664e98"></div>
<div rect="151,55,28,2" style="background: #664e98"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #b18cf2">CHỈ DẪN TẢI MẪU</text></div>
<div rect="16,14,20,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #664e98">D</text></div>
<div rect="36,14,20,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #664e98">Ấ</text></div>
<div rect="56,14,20,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #664e98">U</text></div>
<div rect="96,14,20,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #664e98">S</text></div>
<div rect="116,14,20,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #664e98">Ó</text></div>
<div rect="136,14,20,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #664e98">N</text></div>
<div rect="156,14,20,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #664e98">G</text></div>
</scene>
<script>
import { s4a_oscilloscope_label_add, s4a_oscilloscope_label_setup, s4a_oscilloscope_label_step } from "typo/s4a-oscilloscope-label";
function init() {
  s4a_oscilloscope_label_add(#l0);
  s4a_oscilloscope_label_add(#l1);
  s4a_oscilloscope_label_add(#l2);
  s4a_oscilloscope_label_add(#l3);
  s4a_oscilloscope_label_add(#l4);
  s4a_oscilloscope_label_add(#l5);
  s4a_oscilloscope_label_add(#l6);
  s4a_oscilloscope_label_setup(#664e98, #f3dcff, 9100ms);
}
function update(dt: time) { s4a_oscilloscope_label_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-oscilloscope-label.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
