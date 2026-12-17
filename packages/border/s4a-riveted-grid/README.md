# TÁN ĐINH · border/s4a-riveted-grid

Tán đinh tách hai hàng so le, mỗi tán lên sáng rõ trong một đoạn nhịp dài.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 9000 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="5,17,182,26"><text style="font-family: pixel16; text-align: center; color: #fbe3a9">TÁN ĐINH</text></div>
<div rect="5,42,182,13"><text style="font-family: pixel8; text-align: center; color: #f4a770">ĐÈN VEN CẢNG</text></div>
<script for="cv">
import { setup, step, paint } from "border/s4a-riveted-grid";
function init() { setup(cv.w, cv.h, 0, 9000ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/border-s4a-riveted-grid.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
