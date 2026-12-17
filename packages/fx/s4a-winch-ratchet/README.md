# TỜI KÉO · fx/s4a-winch-ratchet

Bánh cóc tuyến tính dịch từng răng; cần hãm nhìn rõ lúc nhấc lên và gài xuống.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 9060 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4a-winch-ratchet";
function init() { setup(cv.w, cv.h, 0, 9060ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/fx-s4a-winch-ratchet.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
