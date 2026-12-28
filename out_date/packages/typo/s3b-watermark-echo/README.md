# typo/s3b-watermark-echo 0.1.0

Dòng chính vẫn rõ. Một lớp chữ tối ở dưới trượt theo nhịp khác, mờ dần theo khoảng cách, không dùng đổ bóng CSS.

## API

`s3b_watermark_echo_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s3b_watermark_echo_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 11100); gọi `s3b_watermark_echo_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng. Thêm lớp nét thứ hai trước dòng chính, dùng s3b_watermark_echo_ghost(e: el) theo cùng thứ tự từng chữ (tối đa 16).

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Phản chiếu trên hồ</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="33,25,16,26"><text id="g0" style="font-family:pixel16;color:#355585">M</text></div>
<div rect="51,25,16,26"><text id="g1" style="font-family:pixel16;color:#355585">A</text></div>
<div rect="69,25,16,26"><text id="g2" style="font-family:pixel16;color:#355585">T</text></div>
<div rect="87,25,16,26"><text id="g3" style="font-family:pixel16;color:#355585">N</text></div>
<div rect="105,25,16,26"><text id="g4" style="font-family:pixel16;color:#355585">U</text></div>
<div rect="123,25,16,26"><text id="g5" style="font-family:pixel16;color:#355585">O</text></div>
<div rect="141,25,16,26"><text id="g6" style="font-family:pixel16;color:#355585">C</text></div>
<div rect="33,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">M</text></div>
<div rect="51,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">A</text></div>
<div rect="69,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">T</text></div>
<div rect="87,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="105,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">U</text></div>
<div rect="123,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">O</text></div>
<div rect="141,24,16,26"><text id="w6" style="font-family:pixel16;color:#f5deab">C</text></div>
</scene>
<script>
import { s3b_watermark_echo_add, s3b_watermark_echo_setup, s3b_watermark_echo_step, s3b_watermark_echo_ghost } from "typo/s3b-watermark-echo";
function init() { s3b_watermark_echo_add(#w0); s3b_watermark_echo_add(#w1); s3b_watermark_echo_add(#w2); s3b_watermark_echo_add(#w3); s3b_watermark_echo_add(#w4); s3b_watermark_echo_add(#w5); s3b_watermark_echo_add(#w6); s3b_watermark_echo_ghost(#g0); s3b_watermark_echo_ghost(#g1); s3b_watermark_echo_ghost(#g2); s3b_watermark_echo_ghost(#g3); s3b_watermark_echo_ghost(#g4); s3b_watermark_echo_ghost(#g5); s3b_watermark_echo_ghost(#g6); s3b_watermark_echo_setup(11100); }
function update(dt: time) { s3b_watermark_echo_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s3b-watermark-echo.dom`. Không cần mạng hay tài nguyên ngoài gói.
