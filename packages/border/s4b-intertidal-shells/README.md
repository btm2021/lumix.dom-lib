# border/s4b-intertidal-shells 0.1.0

Hai nửa vỏ trên viền gập vào trục, một bên giữ nét sâu còn bên kia sáng khi mở. Hình vỏ không dùng ảnh.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 13100 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. Chừa ít nhất 8 px ở mỗi cạnh.

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="17,19,158,26"><text id="title" style="font-family:pixel16; color:#fff5d5; text-align:center">LUMIX</text></div>
</scene>
<script for="cv">
import { setup, step, paint } from "border/s4b-intertidal-shells";
function init() { setup(cv.w, cv.h, 13100); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-s4b-intertidal-shells.dom`. Không cần mạng hay tài nguyên ngoài gói.
