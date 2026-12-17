# typo/s3b-compass-quartets 0.1.0

Mỗi nhóm đi một hướng của la bàn ở một thời điểm riêng. Nhóm chờ vẫn giữ dòng đọc, không kéo chạy cả dòng.

## API

`s3b_compass_quartets_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s3b_compass_quartets_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 9800); gọi `s3b_compass_quartets_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Bốn hướng</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="24,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">H</text></div>
<div rect="42,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">U</text></div>
<div rect="60,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">O</text></div>
<div rect="78,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="96,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">G</text></div>
<div rect="114,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">G</text></div>
<div rect="132,24,16,26"><text id="w6" style="font-family:pixel16;color:#f5deab">I</text></div>
<div rect="150,24,16,26"><text id="w7" style="font-family:pixel16;color:#f5deab">O</text></div>
</scene>
<script>
import { s3b_compass_quartets_add, s3b_compass_quartets_setup, s3b_compass_quartets_step } from "typo/s3b-compass-quartets";
function init() { s3b_compass_quartets_add(#w0); s3b_compass_quartets_add(#w1); s3b_compass_quartets_add(#w2); s3b_compass_quartets_add(#w3); s3b_compass_quartets_add(#w4); s3b_compass_quartets_add(#w5); s3b_compass_quartets_add(#w6); s3b_compass_quartets_add(#w7); s3b_compass_quartets_setup(9800); }
function update(dt: time) { s3b_compass_quartets_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s3b-compass-quartets.dom`. Không cần mạng hay tài nguyên ngoài gói.
