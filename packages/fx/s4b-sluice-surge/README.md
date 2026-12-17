# fx/s4b-sluice-surge 0.1.0

Hai cửa xả nâng lên lệch nhịp; khối nước tách thành đoạn khi tràn qua. Không biểu diễn điều khiển thật.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 9400 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s4b-sluice-surge";
function init() { setup(cv.w, cv.h, 9400); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s4b-sluice-surge.dom`. Không cần mạng hay tài nguyên ngoài gói.
