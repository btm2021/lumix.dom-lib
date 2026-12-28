# fx/s4b-sounding-disk 0.1.0

Đĩa đo độ trong hạ xuống, phần dưới cắt theo mặt nước và mất nét dần; tránh gọi là phép đo quang học thật.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 15400 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s4b-sounding-disk";
function init() { setup(cv.w, cv.h, 15400); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s4b-sounding-disk.dom`. Không cần mạng hay tài nguyên ngoài gói.
