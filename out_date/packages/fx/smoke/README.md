# fx/smoke 0.1.0

khói: những đụm khói nhỏ bốc lên từ một điểm, to dần và mờ dần, trôi theo gió. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, src: int, windv: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..24 (14) Số đụm, `tint` grey|warm|blue (grey) Màu, `src` 0..100 (50) Vị trí nguồn (%), `windv` -10..10 (2) Gió ngang, `speedv` 1..10 (2) Tốc độ bốc.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/smoke";
function init() { setup(cv.w, cv.h, 14, 0, 50, 2, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-smoke.dom`.
