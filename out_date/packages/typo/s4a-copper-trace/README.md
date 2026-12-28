# ĐỒNG DẪN · typo/s4a-copper-trace

Mạch chữ truyền trước vào vị trí lẻ rồi hồi qua vị trí chẵn, không bỏ các chữ chẵn tối hẳn.

## API

`s4a_copper_trace_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_copper_trace_setup(basev, accentv, timev)` và `s4a_copper_trace_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #19100a"></div>
<div rect="12,5,28,2" style="background: #a1873c"></div>
<div rect="151,55,28,2" style="background: #a1873c"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #f5c85f">ĐƯỜNG NỐI THỨ HAI</text></div>
<div rect="16,14,20,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #a1873c">Đ</text></div>
<div rect="36,14,20,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #a1873c">Ồ</text></div>
<div rect="56,14,20,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #a1873c">N</text></div>
<div rect="76,14,20,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #a1873c">G</text></div>
<div rect="116,14,20,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #a1873c">D</text></div>
<div rect="136,14,20,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #a1873c">Ẫ</text></div>
<div rect="156,14,20,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #a1873c">N</text></div>
</scene>
<script>
import { s4a_copper_trace_add, s4a_copper_trace_setup, s4a_copper_trace_step } from "typo/s4a-copper-trace";
function init() {
  s4a_copper_trace_add(#l0);
  s4a_copper_trace_add(#l1);
  s4a_copper_trace_add(#l2);
  s4a_copper_trace_add(#l3);
  s4a_copper_trace_add(#l4);
  s4a_copper_trace_add(#l5);
  s4a_copper_trace_add(#l6);
  s4a_copper_trace_setup(#a1873c, #fff0bc, 8560ms);
}
function update(dt: time) { s4a_copper_trace_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-copper-trace.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
