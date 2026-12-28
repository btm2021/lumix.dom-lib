# CẦU CẢNG · bg/s4a-dock-crane-silhouette

Cần cẩu giữ hình bóng trên bờ, móc hàng qua lại khác nhịp ở phía sau chữ.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 8800 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="5,17,182,26"><text style="font-family: pixel16; text-align: center; color: #fbe3a9">CẦU CẢNG</text></div>
<script for="cv">
import { setup, step, paint } from "bg/s4a-dock-crane-silhouette";
function init() { setup(cv.w, cv.h, 0, 8800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/bg-s4a-dock-crane-silhouette.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
