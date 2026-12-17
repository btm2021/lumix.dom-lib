# bg/s4b-eddy-streamlines 0.1.0

Các đường dòng uốn vào hai tâm xoáy đối nhau. Vệt phía ngoài lệch tốc độ; giữa không dùng đường quá sáng.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 14500 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="15,17,162,26"><text id="title" style="font-family:pixel16; color:#ffffef; text-align:center">LUMIX</text></div>
<div rect="15,44,162,13"><text id="tagline" style="font-family:pixel8; color:#dfe9f0; text-align:center">Thuỷ văn</text></div>
</scene>
<script for="cv">
import { setup, step, paint } from "bg/s4b-eddy-streamlines";
function init() { setup(cv.w, cv.h, 14500); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/bg-s4b-eddy-streamlines.dom`. Không cần mạng hay tài nguyên ngoài gói.
