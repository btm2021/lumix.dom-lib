# typo/s3b-ridge-index 0.1.0

Đỉnh cao chạy dọc dải chữ theo bậc, tạm dừng ở hai vai; mỗi chữ trở về thấp từ từ thay vì nhấp nháy.

## API

`s3b_ridge_index_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s3b_ridge_index_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 8500); gọi `s3b_ridge_index_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Dòng chữ qua đỉnh</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="15,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">C</text></div>
<div rect="33,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">A</text></div>
<div rect="51,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">O</text></div>
<div rect="69,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="87,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">G</text></div>
<div rect="105,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">U</text></div>
<div rect="123,24,16,26"><text id="w6" style="font-family:pixel16;color:#f5deab">Y</text></div>
<div rect="141,24,16,26"><text id="w7" style="font-family:pixel16;color:#f5deab">E</text></div>
<div rect="159,24,16,26"><text id="w8" style="font-family:pixel16;color:#f5deab">N</text></div>
</scene>
<script>
import { s3b_ridge_index_add, s3b_ridge_index_setup, s3b_ridge_index_step } from "typo/s3b-ridge-index";
function init() { s3b_ridge_index_add(#w0); s3b_ridge_index_add(#w1); s3b_ridge_index_add(#w2); s3b_ridge_index_add(#w3); s3b_ridge_index_add(#w4); s3b_ridge_index_add(#w5); s3b_ridge_index_add(#w6); s3b_ridge_index_add(#w7); s3b_ridge_index_add(#w8); s3b_ridge_index_setup(8500); }
function update(dt: time) { s3b_ridge_index_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s3b-ridge-index.dom`. Không cần mạng hay tài nguyên ngoài gói.
