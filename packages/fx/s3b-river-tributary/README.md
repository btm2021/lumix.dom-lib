# fx/s3b-river-tributary 0.1.0

Ba dòng nhỏ từ ba độ cao dồn vào một dòng chính. Mỗi nhánh có chấm đầu; sau hợp lưu, vệt tròn chạy thành một dải đơn.

## API

\`setup(w, h, period)\` nhận kích thước và chu kỳ 9300 ms (3.600–24.000 ms), \`step(dt)\` lấy thời gian khung, \`paint()\` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s3b-river-tributary";
function init() { setup(cv.w, cv.h, 9300); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s3b-river-tributary.dom`. Không cần mạng hay tài nguyên ngoài gói.
