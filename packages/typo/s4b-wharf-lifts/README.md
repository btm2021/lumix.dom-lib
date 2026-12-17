# typo/s4b-wharf-lifts 0.1.0

Nâng từng cặp chữ theo hai cấp. Cặp ở nửa bên kia chờ qua một pha rồi đi ngược về bệ.

## API

`s4b_wharf_lifts_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s4b_wharf_lifts_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 11100); gọi `s4b_wharf_lifts_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Chốt nâng bến</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="33,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">B</text></div>
<div rect="53,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">Ế</text></div>
<div rect="73,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="99,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="119,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">E</text></div>
<div rect="139,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">O</text></div>
</scene>
<script>
import { s4b_wharf_lifts_add, s4b_wharf_lifts_setup, s4b_wharf_lifts_step } from "typo/s4b-wharf-lifts";
function init() { s4b_wharf_lifts_add(#w0); s4b_wharf_lifts_add(#w1); s4b_wharf_lifts_add(#w2); s4b_wharf_lifts_add(#w3); s4b_wharf_lifts_add(#w4); s4b_wharf_lifts_add(#w5); s4b_wharf_lifts_setup(11100); }
function update(dt: time) { s4b_wharf_lifts_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s4b-wharf-lifts.dom`. Không cần mạng hay tài nguyên ngoài gói.
