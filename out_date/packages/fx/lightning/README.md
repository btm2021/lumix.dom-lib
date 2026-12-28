# fx/lightning 0.1.0

tia chớp nhẹ: thỉnh thoảng một tia chớp gấp khúc loé rồi tắt dần trong chưa đầy nửa giây, không nháy cả màn hình. Canvas đục (đen bên trong): đặt dưới nội dung. Chỉ vẽ điểm của hiệu ứng, không `clear`.

## API

- `enum Tint`
- `setup(w: int, h: int, gap: int, tintv: int, rows: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `gap` 1000..15000 (4000) Khoảng cách (ms), `tint` white|violet|gold (white) Màu, `rows` 16..64 (48) Chiều dài (hàng).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/lightning";
function init() { setup(cv.w, cv.h, 4000, 0, 48); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` chỉ chạy lại khi vị trí đổi. Cảnh thử: `packages/TESTS/scenes/fx-lightning.dom`.
