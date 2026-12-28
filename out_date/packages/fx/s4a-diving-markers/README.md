# DẤU LẶN · fx/s4a-diving-markers

Đồ họa dấu lặn chuyển từ mặt nước xuống mốc cư trú; không dùng như thiết bị lặn hoặc số đo.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 11300 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4a-diving-markers";
function init() { setup(cv.w, cv.h, 0, 11300ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/fx-s4a-diving-markers.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
