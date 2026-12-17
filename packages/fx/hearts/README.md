# fx/hearts 0.1.0

tim bay: tim nhỏ 3x3 và lớn 5x4 bay lên, đung đưa nhẹ, màu hồng, đỏ hoặc tím. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..24 (12) Số trái tim, `tint` pink|red|violet (pink) Màu, `speedv` 1..10 (2) Tốc độ bay.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/hearts";
function init() { setup(cv.w, cv.h, 12, 0, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-hearts.dom`.
