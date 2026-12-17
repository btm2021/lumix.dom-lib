# TAI GIẰNG · border/s4a-cable-web-tabs

Tai giằng có đội đường chéo ngắn, từng cái bật vào khung viền gần góc.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 8300 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="5,17,182,26"><text style="font-family: pixel16; text-align: center; color: #fff0bc">TAI GIẰNG</text></div>
<div rect="5,42,182,13"><text style="font-family: pixel8; text-align: center; color: #f5c85f">ĐÈN VEN CẢNG</text></div>
<script for="cv">
import { setup, step, paint } from "border/s4a-cable-web-tabs";
function init() { setup(cv.w, cv.h, 0, 8300ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/border-s4a-cable-web-tabs.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
