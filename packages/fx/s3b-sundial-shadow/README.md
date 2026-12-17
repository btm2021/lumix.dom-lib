# fx/s3b-sundial-shadow 0.1.0

Bóng cọc đổi hướng trên mặt đồng hồ mặt trời dạng chấm mốc. Tia sáng quay theo một chu kỳ minh hoạ, không hiển thị giờ thật.

## API

\`setup(w, h, period)\` nhận kích thước và chu kỳ 10600 ms (3.600–24.000 ms), \`step(dt)\` lấy thời gian khung, \`paint()\` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s3b-sundial-shadow";
function init() { setup(cv.w, cv.h, 10600); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s3b-sundial-shadow.dom`. Không cần mạng hay tài nguyên ngoài gói.
