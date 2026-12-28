# fx/s3b-blossom-calendar 0.1.0

Hoa bốn phần hé theo thứ tự, cánh sau dài hơn cánh trước và tâm đổi hình ở cuối nhịp. Tên gợi mùa, không phải lịch thật.

## API

\`setup(w, h, period)\` nhận kích thước và chu kỳ 10100 ms (3.600–24.000 ms), \`step(dt)\` lấy thời gian khung, \`paint()\` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s3b-blossom-calendar";
function init() { setup(cv.w, cv.h, 10100); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s3b-blossom-calendar.dom`. Không cần mạng hay tài nguyên ngoài gói.
