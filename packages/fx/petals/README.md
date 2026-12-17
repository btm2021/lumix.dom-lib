# fx/petals 0.1.0

cánh hoa: cánh nhỏ 3x2 / 2x3 bay chéo, rung nhẹ, màu hồng, trắng hoặc đào. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, windv: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..32 (24) Số cánh, `tint` pink|white|peach (pink) Màu cánh, `windv` -10..10 (3) Gió ngang, `speedv` 1..10 (2) Tốc độ rơi.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/petals";
function init() { setup(cv.w, cv.h, 24, 0, 3, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-petals.dom`.
