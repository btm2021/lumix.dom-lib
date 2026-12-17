# typo/s3b-season-cut 0.1.0

Đầu và cuối dòng đổi bốn sắc theo thứ tự mùa. Mỗi lần chỉ nhóm đang mở dịch xuống rõ; nhóm kia để nét đậm vừa đủ đọc.

## API

`s3b_season_cut_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s3b_season_cut_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 10200); gọi `s3b_season_cut_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Nhịp bốn mùa</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="42,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">B</text></div>
<div rect="60,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">O</text></div>
<div rect="78,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="96,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">M</text></div>
<div rect="114,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">U</text></div>
<div rect="132,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">A</text></div>
</scene>
<script>
import { s3b_season_cut_add, s3b_season_cut_setup, s3b_season_cut_step } from "typo/s3b-season-cut";
function init() { s3b_season_cut_add(#w0); s3b_season_cut_add(#w1); s3b_season_cut_add(#w2); s3b_season_cut_add(#w3); s3b_season_cut_add(#w4); s3b_season_cut_add(#w5); s3b_season_cut_setup(10200); }
function update(dt: time) { s3b_season_cut_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s3b-season-cut.dom`. Không cần mạng hay tài nguyên ngoài gói.
