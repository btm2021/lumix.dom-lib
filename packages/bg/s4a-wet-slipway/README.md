# DỐC TRIỀU · bg/s4a-wet-slipway

Rãnh dốc ven nước có nhịp miếng phản gãy. Trục phối cảnh tránh phần chữ giữa.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 9150 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="5,17,182,26"><text style="font-family: pixel16; text-align: center; color: #f3dcff">DỐC TRIỀU</text></div>
<script for="cv">
import { setup, step, paint } from "bg/s4a-wet-slipway";
function init() { setup(cv.w, cv.h, 0, 9150ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/bg-s4a-wet-slipway.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
