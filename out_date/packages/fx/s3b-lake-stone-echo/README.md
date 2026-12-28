# fx/s3b-lake-stone-echo 0.1.0

Sỏi lăn ngang dải hồ riêng, rồi ba gợn đồng tâm kéo dài không đối xứng; khác zoom tròn đồng cỡ qua mỗi khung.

## API

\`setup(w, h, period)\` nhận kích thước và chu kỳ 9700 ms (3.600–24.000 ms), \`step(dt)\` lấy thời gian khung, \`paint()\` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s3b-lake-stone-echo";
function init() { setup(cv.w, cv.h, 9700); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s3b-lake-stone-echo.dom`. Không cần mạng hay tài nguyên ngoài gói.
