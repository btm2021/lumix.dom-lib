# typo/s4b-buoy-groups 0.1.0

Cặp chữ thứ nhất nổi sớm, cặp kế giữ chỗ một nhịp rồi bật lên. Mọi chữ lại về dòng chung cuối chu kỳ.

## API

`s4b_buoy_groups_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s4b_buoy_groups_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 8700); gọi `s4b_buoy_groups_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Phao lên xuống</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="56,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">P</text></div>
<div rect="76,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">H</text></div>
<div rect="96,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">A</text></div>
<div rect="116,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">O</text></div>
</scene>
<script>
import { s4b_buoy_groups_add, s4b_buoy_groups_setup, s4b_buoy_groups_step } from "typo/s4b-buoy-groups";
function init() { s4b_buoy_groups_add(#w0); s4b_buoy_groups_add(#w1); s4b_buoy_groups_add(#w2); s4b_buoy_groups_add(#w3); s4b_buoy_groups_setup(8700); }
function update(dt: time) { s4b_buoy_groups_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s4b-buoy-groups.dom`. Không cần mạng hay tài nguyên ngoài gói.
