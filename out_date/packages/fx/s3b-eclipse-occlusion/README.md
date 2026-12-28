# fx/s3b-eclipse-occlusion 0.1.0

Mặt trăng che dần đĩa sáng rồi lướt qua để hở vành. Hai mặt được vẽ theo đúng thứ tự che khuất; không phải đổi màu khung.

## API

\`setup(w, h, period)\` nhận kích thước và chu kỳ 12300 ms (3.600–24.000 ms), \`step(dt)\` lấy thời gian khung, \`paint()\` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s3b-eclipse-occlusion";
function init() { setup(cv.w, cv.h, 12300); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s3b-eclipse-occlusion.dom`. Không cần mạng hay tài nguyên ngoài gói.
