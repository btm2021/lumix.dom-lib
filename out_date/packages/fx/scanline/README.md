# fx/scanline 0.1.0

quét dòng: một dòng sáng chạy dọc tấm kèm đuôi mờ dần như radar / màn CRT; tốc độ âm thì chạy ngược. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, tintv: int, trail: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `tint` green|cyan|amber (green) Màu, `trail` 1..12 (6) Đuôi (dòng), `speedv` -10..10 (4) Tốc độ.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/scanline";
function init() { setup(cv.w, cv.h, 0, 6, 4); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-scanline.dom`.
