# ĐUÔI ÉN · typo/s4a-dovetail-lock

Cặp chữ chẵn lẻ lắp vào từ hai phía; khi chạm trục màu ở đầu hàng mới đổi.

## API

`s4a_dovetail_lock_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_dovetail_lock_setup(basev, accentv, timev)` và `s4a_dovetail_lock_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #081226"></div>
<div rect="12,5,28,2" style="background: #426989"></div>
<div rect="151,55,28,2" style="background: #426989"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #74c6fb">KHỚP GỖ LIỀN MẶT</text></div>
<div rect="19,14,22,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #426989">Đ</text></div>
<div rect="41,14,22,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #426989">U</text></div>
<div rect="63,14,22,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #426989">Ô</text></div>
<div rect="85,14,22,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #426989">I</text></div>
<div rect="129,14,22,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #426989">É</text></div>
<div rect="151,14,22,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #426989">N</text></div>
</scene>
<script>
import { s4a_dovetail_lock_add, s4a_dovetail_lock_setup, s4a_dovetail_lock_step } from "typo/s4a-dovetail-lock";
function init() {
  s4a_dovetail_lock_add(#l0);
  s4a_dovetail_lock_add(#l1);
  s4a_dovetail_lock_add(#l2);
  s4a_dovetail_lock_add(#l3);
  s4a_dovetail_lock_add(#l4);
  s4a_dovetail_lock_add(#l5);
  s4a_dovetail_lock_setup(#426989, #dbf3ff, 6940ms);
}
function update(dt: time) { s4a_dovetail_lock_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-dovetail-lock.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
