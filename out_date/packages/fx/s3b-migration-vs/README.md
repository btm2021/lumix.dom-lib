# fx/s3b-migration-vs 0.1.0

Đàn chim chữ V đổi con dẫn đầu theo vệt đi từ trái sang phải; cánh mỗi chim gập ở thời điểm khác nhau.

## API

\`setup(w, h, period)\` nhận kích thước và chu kỳ 10800 ms (3.600–24.000 ms), \`step(dt)\` lấy thời gian khung, \`paint()\` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s3b-migration-vs";
function init() { setup(cv.w, cv.h, 10800); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s3b-migration-vs.dom`. Không cần mạng hay tài nguyên ngoài gói.
