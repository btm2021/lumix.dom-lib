# typo/s4b-bearing-docks 0.1.0

Chữ tìm vị trí qua ba chốt ngang rồi rời về dòng đọc cùng lúc. Bên trái và phải đi hai hướng, chỗ giữa giữ yên.

## API

`s4b_bearing_docks_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s4b_bearing_docks_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 9400); gọi `s4b_bearing_docks_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Mốc phương vị</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="46,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">H</text></div>
<div rect="66,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">Ư</text></div>
<div rect="86,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">Ớ</text></div>
<div rect="106,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="126,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">G</text></div>
</scene>
<script>
import { s4b_bearing_docks_add, s4b_bearing_docks_setup, s4b_bearing_docks_step } from "typo/s4b-bearing-docks";
function init() { s4b_bearing_docks_add(#w0); s4b_bearing_docks_add(#w1); s4b_bearing_docks_add(#w2); s4b_bearing_docks_add(#w3); s4b_bearing_docks_add(#w4); s4b_bearing_docks_setup(9400); }
function update(dt: time) { s4b_bearing_docks_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s4b-bearing-docks.dom`. Không cần mạng hay tài nguyên ngoài gói.
