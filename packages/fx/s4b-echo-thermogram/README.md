# fx/s4b-echo-thermogram 0.1.0

Sóng vuông phát đầu dòng và lặp qua các cột thấp hơn. Cột xa có độ cao giảm dần, không chỉ nhạt màu.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 9800 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s4b-echo-thermogram";
function init() { setup(cv.w, cv.h, 9800); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s4b-echo-thermogram.dom`. Không cần mạng hay tài nguyên ngoài gói.
