# MẠN TÀU · border/s4a-portside-asymmetry

Hai mạn khác hình học: bên trái khối rộng, bên phải khối hẹp đứt đoạn; ánh chạy theo mép.

## API

`setup(w: int, h: int, palettev: int, ms: time)`, `step(dt: time)`, `paint()`. Chu kỳ mặc định 8700 ms. Canvas đục, đặt dưới nội dung cần đọc.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="5,17,182,26"><text style="font-family: pixel16; text-align: center; color: #ffdbbf">MẠN TÀU</text></div>
<div rect="5,42,182,13"><text style="font-family: pixel8; text-align: center; color: #ec835d">ĐÈN VEN CẢNG</text></div>
<script for="cv">
import { setup, step, paint } from "border/s4a-portside-asymmetry";
function init() { setup(cv.w, cv.h, 0, 8700ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/border-s4a-portside-asymmetry.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
