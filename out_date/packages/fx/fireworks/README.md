# fx/fireworks 0.1.0

pháo hoa nhỏ: vòng tia lửa nở ra, võng xuống và tắt dần, nổ lần lượt ở chỗ ngẫu nhiên; bộ màu lễ hội, ấm hoặc lạnh. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int, size: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..4 (2) Số quả cùng lúc, `tint` festive|warm|cool (festive) Bộ màu, `size` 8..28 (18) Bán kính (px), `speedv` 1..10 (3) Tốc độ.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/fireworks";
function init() { setup(cv.w, cv.h, 2, 0, 18, 3); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-fireworks.dom`.
