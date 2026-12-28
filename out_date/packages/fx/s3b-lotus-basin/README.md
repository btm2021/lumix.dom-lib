# fx/s3b-lotus-basin 0.1.0

Bông sen mở cánh xếp lớp ở giữa, phản chiếu lệch trong đáy nước bằng các nét không bằng nhau, không dùng tài nguyên ảnh.

## API

\`setup(w, h, period)\` nhận kích thước và chu kỳ 11400 ms (3.600–24.000 ms), \`step(dt)\` lấy thời gian khung, \`paint()\` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s3b-lotus-basin";
function init() { setup(cv.w, cv.h, 11400); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s3b-lotus-basin.dom`. Không cần mạng hay tài nguyên ngoài gói.
