# typo/s4b-river-joins 0.1.0

Hai nhóm tiếp cận theo độ cao khác nhau, giữa vòng chúng nhập một dòng và dịch ngang cùng nhau trước khi tách.

## API

`s4b_river_joins_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s4b_river_joins_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 9800); gọi `s4b_river_joins_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Đường hợp lưu</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="13,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">D</text></div>
<div rect="33,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">Ò</text></div>
<div rect="53,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="73,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">G</text></div>
<div rect="99,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">S</text></div>
<div rect="119,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">Ô</text></div>
<div rect="139,24,16,26"><text id="w6" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="159,24,16,26"><text id="w7" style="font-family:pixel16;color:#f5deab">G</text></div>
</scene>
<script>
import { s4b_river_joins_add, s4b_river_joins_setup, s4b_river_joins_step } from "typo/s4b-river-joins";
function init() { s4b_river_joins_add(#w0); s4b_river_joins_add(#w1); s4b_river_joins_add(#w2); s4b_river_joins_add(#w3); s4b_river_joins_add(#w4); s4b_river_joins_add(#w5); s4b_river_joins_add(#w6); s4b_river_joins_add(#w7); s4b_river_joins_setup(9800); }
function update(dt: time) { s4b_river_joins_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s4b-river-joins.dom`. Không cần mạng hay tài nguyên ngoài gói.
