# DẤU BÚA · typo/s4a-hammer-letterset

Sau nhát dập chính là nhát búa phụ nhẹ; chữ nảy hai lần khác biên độ rồi dừng.

## API

`s4a_hammer_letterset_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_hammer_letterset_setup(basev, accentv, timev)` và `s4a_hammer_letterset_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #180910"></div>
<div rect="12,5,28,2" style="background: #ad5149"></div>
<div rect="151,55,28,2" style="background: #ad5149"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #ec835d">ÉP NHÁT THỨ HAI</text></div>
<div rect="19,14,22,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ad5149">D</text></div>
<div rect="41,14,22,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ad5149">Ấ</text></div>
<div rect="63,14,22,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ad5149">U</text></div>
<div rect="107,14,22,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ad5149">B</text></div>
<div rect="129,14,22,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ad5149">Ú</text></div>
<div rect="151,14,22,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ad5149">A</text></div>
</scene>
<script>
import { s4a_hammer_letterset_add, s4a_hammer_letterset_setup, s4a_hammer_letterset_step } from "typo/s4a-hammer-letterset";
function init() {
  s4a_hammer_letterset_add(#l0);
  s4a_hammer_letterset_add(#l1);
  s4a_hammer_letterset_add(#l2);
  s4a_hammer_letterset_add(#l3);
  s4a_hammer_letterset_add(#l4);
  s4a_hammer_letterset_add(#l5);
  s4a_hammer_letterset_setup(#ad5149, #ffdbbf, 8020ms);
}
function update(dt: time) { s4a_hammer_letterset_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-hammer-letterset.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
