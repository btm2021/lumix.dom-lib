# fx/s4b-confluence-waist 0.1.0

Hai dòng dày nhập ở eo giữa và tách ngược tuyến. Nét phía trên đổi sắc sang phía dưới sau điểm hẹp.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 11300 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s4b-confluence-waist";
function init() { setup(cv.w, cv.h, 11300); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s4b-confluence-waist.dom`. Không cần mạng hay tài nguyên ngoài gói.
