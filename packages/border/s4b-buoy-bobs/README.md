# border/s4b-buoy-bobs 0.1.0

Phao ở chỗ cố định, phần đáy thấp và cổ nghiêng theo từng nhịp. Vệt gợn với đèn phao tách thành hai lớp.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 8910 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. Chừa ít nhất 8 px ở mỗi cạnh.

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="17,19,158,26"><text id="title" style="font-family:pixel16; color:#fff5d5; text-align:center">LUMIX</text></div>
</scene>
<script for="cv">
import { setup, step, paint } from "border/s4b-buoy-bobs";
function init() { setup(cv.w, cv.h, 8910); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-s4b-buoy-bobs.dom`. Không cần mạng hay tài nguyên ngoài gói.
