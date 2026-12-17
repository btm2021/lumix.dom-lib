# typo/s3b-delta-forks 0.1.0

Các cặp chữ cùng từ tách dần như nhánh cửa sông rồi trở lại. Hai nửa đăng ký ở nhịp khác nhau để không mất khả năng đọc.

## API

`s3b_delta_forks_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s3b_delta_forks_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 9800); gọi `s3b_delta_forks_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Ngã rẽ</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="33,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">C</text></div>
<div rect="51,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">U</text></div>
<div rect="69,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">A</text></div>
<div rect="87,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">S</text></div>
<div rect="105,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">O</text></div>
<div rect="123,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="141,24,16,26"><text id="w6" style="font-family:pixel16;color:#f5deab">G</text></div>
</scene>
<script>
import { s3b_delta_forks_add, s3b_delta_forks_setup, s3b_delta_forks_step } from "typo/s3b-delta-forks";
function init() { s3b_delta_forks_add(#w0); s3b_delta_forks_add(#w1); s3b_delta_forks_add(#w2); s3b_delta_forks_add(#w3); s3b_delta_forks_add(#w4); s3b_delta_forks_add(#w5); s3b_delta_forks_add(#w6); s3b_delta_forks_setup(9800); }
function update(dt: time) { s3b_delta_forks_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s3b-delta-forks.dom`. Không cần mạng hay tài nguyên ngoài gói.
