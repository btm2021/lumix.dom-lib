# typo/s3b-estuary-recede 0.1.0

Nửa chữ thấp thu về rồi đợt hồi bắt đầu từ phía đối diện. Lực rút chỉ hạ độ sáng và dời nhẹ, không làm chữ biến mất.

## API

`s3b_estuary_recede_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s3b_estuary_recede_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 11800); gọi `s3b_estuary_recede_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Thuỷ triều rút</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="15,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">T</text></div>
<div rect="33,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">H</text></div>
<div rect="51,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">U</text></div>
<div rect="69,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">Y</text></div>
<div rect="87,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">T</text></div>
<div rect="105,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">R</text></div>
<div rect="123,24,16,26"><text id="w6" style="font-family:pixel16;color:#f5deab">I</text></div>
<div rect="141,24,16,26"><text id="w7" style="font-family:pixel16;color:#f5deab">E</text></div>
<div rect="159,24,16,26"><text id="w8" style="font-family:pixel16;color:#f5deab">U</text></div>
</scene>
<script>
import { s3b_estuary_recede_add, s3b_estuary_recede_setup, s3b_estuary_recede_step } from "typo/s3b-estuary-recede";
function init() { s3b_estuary_recede_add(#w0); s3b_estuary_recede_add(#w1); s3b_estuary_recede_add(#w2); s3b_estuary_recede_add(#w3); s3b_estuary_recede_add(#w4); s3b_estuary_recede_add(#w5); s3b_estuary_recede_add(#w6); s3b_estuary_recede_add(#w7); s3b_estuary_recede_add(#w8); s3b_estuary_recede_setup(11800); }
function update(dt: time) { s3b_estuary_recede_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s3b-estuary-recede.dom`. Không cần mạng hay tài nguyên ngoài gói.
