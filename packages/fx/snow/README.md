# fx/snow 0.1.0

tuyết rơi lắc nhẹ, ba lớp xa gần (gần: bông chữ thập 3x3, nhanh, sáng), có gió ngang. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, windv: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..48 (36) Số bông, `tint` white|ice|warm (white) Màu bông, `windv` -10..10 (0) Gió ngang, `speedv` 1..10 (2) Tốc độ rơi.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/snow";
function init() { setup(cv.w, cv.h, 36, 0, 0, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-snow.dom`.
