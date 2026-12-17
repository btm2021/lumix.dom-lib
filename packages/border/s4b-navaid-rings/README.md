# border/s4b-navaid-rings 0.1.0

Mỗi dấu định hướng là vòng dẹt có các gân. Đèn bám từ gân ngoài vào gân trong, không đại diện báo hiệu hàng hải thật.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 12600 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. Chừa ít nhất 8 px ở mỗi cạnh.

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="17,19,158,26"><text id="title" style="font-family:pixel16; color:#fff5d5; text-align:center">LUMIX</text></div>
</scene>
<script for="cv">
import { setup, step, paint } from "border/s4b-navaid-rings";
function init() { setup(cv.w, cv.h, 12600); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-s4b-navaid-rings.dom`. Không cần mạng hay tài nguyên ngoài gói.
