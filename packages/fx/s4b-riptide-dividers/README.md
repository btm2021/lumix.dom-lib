# fx/s4b-riptide-dividers 0.1.0

Các dải cuộn vào khe dòng rút, ở điểm hội thì hướng vệt thay đổi. Chỉ minh hoạ, không cảnh báo an toàn bờ biển.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 11200 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s4b-riptide-dividers";
function init() { setup(cv.w, cv.h, 11200); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s4b-riptide-dividers.dom`. Không cần mạng hay tài nguyên ngoài gói.
