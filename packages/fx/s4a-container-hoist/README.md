# GIÀN NÂNG · fx/s4a-container-hoist

Container rút lên trước khi xe chạy ngang. Chặng hạ hàng chỉ bắt đầu sau khi tới vị trí đỡ.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 10400 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4a-container-hoist";
function init() { setup(cv.w, cv.h, 0, 10400ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/fx-s4a-container-hoist.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
