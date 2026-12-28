# typo/s4b-hull-plumb 0.1.0

Nhóm chữ chia hai phía như dây dọi. Mỗi chữ trải qua một cung nông, gần tâm cung đổi dấu ngang/dọc so với phía đối diện.

## API

`s4b_hull_plumb_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s4b_hull_plumb_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 10800); gọi `s4b_hull_plumb_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Dây dọi thân tàu</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="23,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">T</text></div>
<div rect="43,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">H</text></div>
<div rect="63,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">Â</text></div>
<div rect="83,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="109,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">T</text></div>
<div rect="129,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">À</text></div>
<div rect="149,24,16,26"><text id="w6" style="font-family:pixel16;color:#f5deab">U</text></div>
</scene>
<script>
import { s4b_hull_plumb_add, s4b_hull_plumb_setup, s4b_hull_plumb_step } from "typo/s4b-hull-plumb";
function init() { s4b_hull_plumb_add(#w0); s4b_hull_plumb_add(#w1); s4b_hull_plumb_add(#w2); s4b_hull_plumb_add(#w3); s4b_hull_plumb_add(#w4); s4b_hull_plumb_add(#w5); s4b_hull_plumb_add(#w6); s4b_hull_plumb_setup(10800); }
function update(dt: time) { s4b_hull_plumb_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s4b-hull-plumb.dom`. Không cần mạng hay tài nguyên ngoài gói.
