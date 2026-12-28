# fx/confetti 0.1.0

pháo giấy: mảnh giấy 3x2 màu rơi và xoay, bộ màu tiệc, vàng bạc hoặc pastel. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..40 (32) Số mảnh, `tint` party|gold|pastel (party) Bộ màu, `speedv` 1..10 (2) Tốc độ rơi.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/confetti";
function init() { setup(cv.w, cv.h, 32, 0, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-confetti.dom`.
