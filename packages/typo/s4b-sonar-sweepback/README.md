# typo/s4b-sonar-sweepback 0.1.0

Đầu quét sáng chạy thuận, điểm vọng nhạt chạy ngược. Dòng gốc giữ được nhận dạng giữa hai nhịp.

## API

`s4b_sonar_sweepback_add(e: el)` nhận chữ theo thứ tự đọc (tối đa 16). `s4b_sonar_sweepback_setup(period: int)` nhận chu kỳ 2.200–14.000 ms (mặc định 9600); gọi `s4b_sonar_sweepback_step(dt: time)` mỗi khung. Không đặt CSS track điều khiển chung vị trí/màu/alpha. Chừa ít nhất 9 px xung quanh dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="10,5,172,13"><text id="lead" style="font-family:pixel8;color:#70bec6;text-align:center">Phản hồi quét</text></div>
<div rect="24,54,144,1" style="background:#315360"></div>
<div rect="33,24,16,26"><text id="w0" style="font-family:pixel16;color:#f5deab">S</text></div>
<div rect="53,24,16,26"><text id="w1" style="font-family:pixel16;color:#f5deab">Ó</text></div>
<div rect="73,24,16,26"><text id="w2" style="font-family:pixel16;color:#f5deab">N</text></div>
<div rect="93,24,16,26"><text id="w3" style="font-family:pixel16;color:#f5deab">G</text></div>
<div rect="119,24,16,26"><text id="w4" style="font-family:pixel16;color:#f5deab">Â</text></div>
<div rect="139,24,16,26"><text id="w5" style="font-family:pixel16;color:#f5deab">M</text></div>
</scene>
<script>
import { s4b_sonar_sweepback_add, s4b_sonar_sweepback_setup, s4b_sonar_sweepback_step } from "typo/s4b-sonar-sweepback";
function init() { s4b_sonar_sweepback_add(#w0); s4b_sonar_sweepback_add(#w1); s4b_sonar_sweepback_add(#w2); s4b_sonar_sweepback_add(#w3); s4b_sonar_sweepback_add(#w4); s4b_sonar_sweepback_add(#w5); s4b_sonar_sweepback_setup(9600); }
function update(dt: time) { s4b_sonar_sweepback_step(dt); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/typo-s4b-sonar-sweepback.dom`. Không cần mạng hay tài nguyên ngoài gói.
