# typo/s4b-ebb-snapback 0.1.0

Mép nước đi ngang thì chữ đẩy ra hai phía, phục hồi theo thời gian đã qua ở từng chữ, không hồi đồng loạt.

## API

`s4b_ebb_snapback_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s4b_ebb_snapback_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 12200); gọi `s4b_ebb_snapback_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Vệt nước dội</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="23,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">D</text></div>
<div rect="43,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">Ò</text></div>
<div rect="63,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="83,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">G</text></div>
<div rect="109,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">R</text></div>
<div rect="129,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">Ú</text></div>
<div rect="149,24,16,26"><text id="w6" style="font-family:pixel16;color:#f5deab">T</text></div>
</scene>
<script>
import { s4b_ebb_snapback_add, s4b_ebb_snapback_setup, s4b_ebb_snapback_step } from "typo/s4b-ebb-snapback";
function init() { s4b_ebb_snapback_add(#w0); s4b_ebb_snapback_add(#w1); s4b_ebb_snapback_add(#w2); s4b_ebb_snapback_add(#w3); s4b_ebb_snapback_add(#w4); s4b_ebb_snapback_add(#w5); s4b_ebb_snapback_add(#w6); s4b_ebb_snapback_setup(12200); }
function update(dt: time) { s4b_ebb_snapback_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s4b-ebb-snapback.dom`. Không cần mạng hay tài nguyên ngoài gói.
