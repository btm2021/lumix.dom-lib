# THANG BẾN · bg/s4a-tidal-ladder

Mặt nước lên xuống che từng nấc thang. Đặt dưới chữ hoặc dùng ở khối mô tả hành lang.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 9890 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="5,17,182,26"><text style="font-family: pixel16; text-align: center; color: #dcffcc">THANG BẾN</text></div>
<script for="cv">
import { setup, step, paint } from "bg/s4a-tidal-ladder";
function init() { setup(cv.w, cv.h, 0, 9890ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/bg-s4a-tidal-ladder.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
