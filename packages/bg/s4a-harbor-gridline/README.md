# LƯỚI CẢNG · bg/s4a-harbor-gridline

Lưới trắc đạc địa hình chia dải; các mốc ở giao tuyến hiện theo trình tự riêng.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 10200 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="5,17,182,26"><text style="font-family: pixel16; text-align: center; color: #dbf3ff">LƯỚI CẢNG</text></div>
<script for="cv">
import { setup, step, paint } from "bg/s4a-harbor-gridline";
function init() { setup(cv.w, cv.h, 0, 10200ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/bg-s4a-harbor-gridline.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
