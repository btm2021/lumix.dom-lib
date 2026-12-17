# fx/rain 0.1.0

mưa: vệt rơi nhanh, nghiêng được, đuôi mờ, ba lớp xa gần. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, slant: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..48 (40) Số hạt mưa, `tint` blue|white|teal (blue) Màu mưa, `slant` -4..4 (1) Độ nghiêng, `speedv` 1..10 (2) Tốc độ rơi.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/rain";
function init() { setup(cv.w, cv.h, 40, 0, 1, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-rain.dom`.
