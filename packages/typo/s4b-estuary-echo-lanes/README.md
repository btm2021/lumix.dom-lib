# typo/s4b-estuary-echo-lanes 0.1.0

Lớp chữ vọng đi dưới dòng chính; nửa đầu lệch trái, nửa sau lệch phải và tan theo nhịp khác nhau. Chữ chính không đổi sáng mạnh.

## API

`s4b_estuary_echo_lanes_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s4b_estuary_echo_lanes_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 11900); gọi `s4b_estuary_echo_lanes_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng. Thêm lớp nét thứ hai trước dòng chính, dùng s4b_estuary_echo_lanes_ghost(e: el) theo cùng thứ tự từng chữ (tối đa 16).

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Lớp vọng cửa sông</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="23,25,16,26"><text id="g0" style="font-family:pixel16;color:#355585">C</text></div>
<div rect="43,25,16,26"><text id="g1" style="font-family:pixel16;color:#355585">Ử</text></div>
<div rect="63,25,16,26"><text id="g2" style="font-family:pixel16;color:#355585">A</text></div>
<div rect="89,25,16,26"><text id="g3" style="font-family:pixel16;color:#355585">S</text></div>
<div rect="109,25,16,26"><text id="g4" style="font-family:pixel16;color:#355585">Ô</text></div>
<div rect="129,25,16,26"><text id="g5" style="font-family:pixel16;color:#355585">N</text></div>
<div rect="149,25,16,26"><text id="g6" style="font-family:pixel16;color:#355585">G</text></div>
<div rect="23,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">C</text></div>
<div rect="43,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">Ử</text></div>
<div rect="63,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">A</text></div>
<div rect="89,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">S</text></div>
<div rect="109,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">Ô</text></div>
<div rect="129,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="149,24,16,26"><text id="w6" style="font-family:pixel16;color:#f5deab">G</text></div>
</scene>
<script>
import { s4b_estuary_echo_lanes_add, s4b_estuary_echo_lanes_setup, s4b_estuary_echo_lanes_step, s4b_estuary_echo_lanes_ghost } from "typo/s4b-estuary-echo-lanes";
function init() { s4b_estuary_echo_lanes_add(#w0); s4b_estuary_echo_lanes_add(#w1); s4b_estuary_echo_lanes_add(#w2); s4b_estuary_echo_lanes_add(#w3); s4b_estuary_echo_lanes_add(#w4); s4b_estuary_echo_lanes_add(#w5); s4b_estuary_echo_lanes_add(#w6); s4b_estuary_echo_lanes_ghost(#g0); s4b_estuary_echo_lanes_ghost(#g1); s4b_estuary_echo_lanes_ghost(#g2); s4b_estuary_echo_lanes_ghost(#g3); s4b_estuary_echo_lanes_ghost(#g4); s4b_estuary_echo_lanes_ghost(#g5); s4b_estuary_echo_lanes_ghost(#g6); s4b_estuary_echo_lanes_setup(11900); }
function update(dt: time) { s4b_estuary_echo_lanes_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s4b-estuary-echo-lanes.dom`. Không cần mạng hay tài nguyên ngoài gói.
