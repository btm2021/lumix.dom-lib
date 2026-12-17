# bg/aurora 0.1.0

Màn sáng cực quang: dải màu dọc uốn nhẹ, trôi chậm; dựng trên `bg/field` (hợp nhất với bảng neon).

## API

- `setup(w: int, h: int, pal: int, width: int, sway: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `pal` neon|ocean|fire|rainbow|gold|sunset (0) bảng màu, `width` 24..192 (64) bề rộng màn (px), `sway` 0..20 (6) độ nghiêng, `period` 0..60000 (12000) chu kỳ (ms, 0 = đứng).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/aurora";
function init() { setup(cv.w, cv.h, 0, 64, 6, 12000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-aurora.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 1536 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 45.3 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
