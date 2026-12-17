# fx/embers 0.1.0

tàn lửa: tia lửa nhỏ bay lên, đổi màu theo độ cao từ vàng nóng sang đỏ sẫm; bộ màu lửa, xanh lục hoặc xanh dương. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..40 (36) Số tàn lửa, `tint` fire|green|blue (fire) Màu, `speedv` 1..10 (2) Tốc độ bay.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/embers";
function init() { setup(cv.w, cv.h, 36, 0, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-embers.dom`.
