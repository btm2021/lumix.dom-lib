# fx/bubbles 0.1.0

bong bóng: vòng nhỏ / vừa / lớn nổi lên và lắc nhẹ, có điểm sáng. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..24 (14) Số bong bóng, `tint` cyan|pink|white (cyan) Màu, `speedv` 1..10 (2) Tốc độ nổi.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/bubbles";
function init() { setup(cv.w, cv.h, 14, 0, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-bubbles.dom`.
