# NẸP LƯỢN · border/s4a-wavecut-seam

Nẹp theo sóng hai bậc nhỏ, lệch đối xứng theo phương ngang, không dạt vào chữ.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 8310 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="5,17,182,26"><text style="font-family: pixel16; text-align: center; color: #dbf3ff">NẸP LƯỢN</text></div>
<div rect="5,42,182,13"><text style="font-family: pixel8; text-align: center; color: #74c6fb">ĐÈN VEN CẢNG</text></div>
<script for="cv">
import { setup, step, paint } from "border/s4a-wavecut-seam";
function init() { setup(cv.w, cv.h, 0, 8310ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/border-s4a-wavecut-seam.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
