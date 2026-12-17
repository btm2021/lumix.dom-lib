# fx/sweep 0.1.0

quét sáng: thanh sáng dọc có mép mờ quét ngang qua tấm, nghỉ một lúc rồi quét tiếp. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, widthv: int, tintv: int, speedv: int, pause: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `widthv` 3..21 (9) Bề rộng (px), `tint` white|gold|cyan (white) Màu, `speedv` 1..10 (4) Tốc độ, `pause` 0..10000 (1500) Nghỉ (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/sweep";
function init() { setup(cv.w, cv.h, 9, 0, 4, 1500); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-sweep.dom`.
