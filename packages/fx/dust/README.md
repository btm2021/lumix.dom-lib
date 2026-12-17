# fx/dust 0.1.0

bụi vàng: hạt bụi trôi chậm lên trên, lệch nhẹ sang bên, vài hạt nhấp nháy. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..48 (32) Số hạt, `tint` gold|silver|rose (gold) Màu, `speedv` 1..10 (1) Tốc độ trôi.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/dust";
function init() { setup(cv.w, cv.h, 32, 0, 1); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-dust.dom`.
