# fx/s4b-seiche-counterflow 0.1.0

Hai phần lòng hồ lên xuống ngược, đường ở giữa tạm đứng rồi đổi hướng. Mô hình trực quan không đo mực nước.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 14500 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s4b-seiche-counterflow";
function init() { setup(cv.w, cv.h, 14500); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s4b-seiche-counterflow.dom`. Không cần mạng hay tài nguyên ngoài gói.
