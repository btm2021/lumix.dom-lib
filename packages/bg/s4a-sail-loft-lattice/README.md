# XƯỞNG BUỒM · bg/s4a-sail-loft-lattice

Mái xưởng buồm có lưới chéo, ánh cửa trên trần chạy dọc nhưng không lấn vùng chữ.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 9400 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="5,17,182,26"><text style="font-family: pixel16; text-align: center; color: #fff0bc">XƯỞNG BUỒM</text></div>
<script for="cv">
import { setup, step, paint } from "bg/s4a-sail-loft-lattice";
function init() { setup(cv.w, cv.h, 0, 9400ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/bg-s4a-sail-loft-lattice.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
