# fx/ripple 0.1.0

sóng nước: vòng elip dẹt lan ra từ điểm ngẫu nhiên, mờ dần, có vòng phụ phía trong. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, size: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..4 (2) Số gợn sóng, `tint` aqua|white|gold (aqua) Màu, `size` 8..30 (24) Bán kính tối đa (px), `speedv` 1..10 (3) Tốc độ.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/ripple";
function init() { setup(cv.w, cv.h, 2, 0, 24, 3); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-ripple.dom`.
