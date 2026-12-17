# fx/meteor 0.1.0

sao băng: vệt sao chạy chéo (dốc 1:2) với đuôi mờ dần, mỗi sao nghỉ ngẫu nhiên rồi lao tiếp. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, tail: int, speedv: int, dirv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..4 (3) Số sao, `tint` white|gold|cyan (white) Màu, `tail` 4..16 (12) Đuôi (px), `speedv` 1..10 (3) Tốc độ, `dirv` right|left (right) Hướng.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/meteor";
function init() { setup(cv.w, cv.h, 3, 0, 12, 3, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-meteor.dom`.
