# KHUÔN LÒ · typo/s4a-sprung-stencil

Dao động ở chữ xa bản lề mạnh hơn, sau đó giảm dần cùng pha đóng khuôn.

## API

`s4a_sprung_stencil_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_sprung_stencil_setup(basev, accentv, timev)` và `s4a_sprung_stencil_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #180910"></div>
<div rect="12,5,28,2" style="background: #ad5149"></div>
<div rect="151,55,28,2" style="background: #ad5149"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #ec835d">ĐÓNG VÀ MỞ LÁ</text></div>
<div rect="16,14,20,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ad5149">K</text></div>
<div rect="36,14,20,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ad5149">H</text></div>
<div rect="56,14,20,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ad5149">U</text></div>
<div rect="76,14,20,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ad5149">Ô</text></div>
<div rect="96,14,20,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ad5149">N</text></div>
<div rect="136,14,20,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ad5149">L</text></div>
<div rect="156,14,20,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #ad5149">Ò</text></div>
</scene>
<script>
import { s4a_sprung_stencil_add, s4a_sprung_stencil_setup, s4a_sprung_stencil_step } from "typo/s4a-sprung-stencil";
function init() {
  s4a_sprung_stencil_add(#l0);
  s4a_sprung_stencil_add(#l1);
  s4a_sprung_stencil_add(#l2);
  s4a_sprung_stencil_add(#l3);
  s4a_sprung_stencil_add(#l4);
  s4a_sprung_stencil_add(#l5);
  s4a_sprung_stencil_add(#l6);
  s4a_sprung_stencil_setup(#ad5149, #ffdbbf, 7480ms);
}
function update(dt: time) { s4a_sprung_stencil_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-sprung-stencil.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
