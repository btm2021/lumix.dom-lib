# typo/s3b-rainline-weft 0.1.0

Chữ chia hai lớp như sợi ngang. Nhóm trên xuống trước, nhóm dưới đi một nhịp khác; chữ lệch ngang theo hai hướng rồi đứng cùng một dòng.

## API

`s3b_rainline_weft_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s3b_rainline_weft_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 8200); gọi `s3b_rainline_weft_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Dệt nét mưa</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="42,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">M</text></div>
<div rect="60,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">U</text></div>
<div rect="78,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">A</text></div>
<div rect="96,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">L</text></div>
<div rect="114,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">U</text></div>
<div rect="132,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">A</text></div>
</scene>
<script>
import { s3b_rainline_weft_add, s3b_rainline_weft_setup, s3b_rainline_weft_step } from "typo/s3b-rainline-weft";
function init() { s3b_rainline_weft_add(#w0); s3b_rainline_weft_add(#w1); s3b_rainline_weft_add(#w2); s3b_rainline_weft_add(#w3); s3b_rainline_weft_add(#w4); s3b_rainline_weft_add(#w5); s3b_rainline_weft_setup(8200); }
function update(dt: time) { s3b_rainline_weft_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s3b-rainline-weft.dom`. Không cần mạng hay tài nguyên ngoài gói.
