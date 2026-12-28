# LA BÀN · fx/s4a-bearing-card

La bàn trình diễn đổi hướng trên mười hai mốc, nguồn góc là hiệu ứng và không phải cảm biến.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 9800 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4a-bearing-card";
function init() { setup(cv.w, cv.h, 0, 9800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/fx-s4a-bearing-card.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
