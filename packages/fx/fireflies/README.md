# fx/fireflies 0.1.0

đom đóm: chấm sáng lang thang theo quỹ đạo chậm, thở sáng tối, lúc sáng nhất có quầng chữ thập. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..24 (16) Số đom đóm, `tint` lime|amber|blue (lime) Màu, `speedv` 1..10 (2) Tốc độ.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/fireflies";
function init() { setup(cv.w, cv.h, 16, 0, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-fireflies.dom`.
