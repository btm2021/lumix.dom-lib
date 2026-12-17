# fx/spotlight 0.1.0

đèn rọi: vệt sáng tròn 3 vòng (mờ, vừa, sáng) lướt qua lại và nhấp nhô nhẹ. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, radius: int, tintv: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `radius` 6..30 (14) Bán kính (px), `tint` white|warm|cyan (white) Màu, `speedv` 1..10 (3) Tốc độ.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/spotlight";
function init() { setup(cv.w, cv.h, 14, 0, 3); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-spotlight.dom`.
