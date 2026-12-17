# bg/s3b-shoal-caustics 0.1.0

Hai trường gợn sáng gặp nhau dưới mặt nước. Chỉ chỗ giao mới tăng sáng, tạo hình tụ quang đổi vị trí; không dùng hạt.

## API

\`setup(w, h, period)\` nhận kích thước và chu kỳ 12000 ms (3.600–24.000 ms), \`step(dt)\` lấy thời gian khung, \`paint()\` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="15,17,162,26"><text id="title" style="font-family:pixel16; color:#ffffef; text-align:center">LUMIX</text></div>
<div rect="15,44,162,13"><text id="tagline" style="font-family:pixel8; color:#dfe9f0; text-align:center">Phong cảnh</text></div>
</scene>
<script for="cv">
import { setup, step, paint } from "bg/s3b-shoal-caustics";
function init() { setup(cv.w, cv.h, 12000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/bg-s3b-shoal-caustics.dom`. Không cần mạng hay tài nguyên ngoài gói.
