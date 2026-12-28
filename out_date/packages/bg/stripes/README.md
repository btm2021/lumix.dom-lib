# bg/stripes 0.1.0

Sọc chéo chạy ngang qua nền: một vệt màu mỗi vòng bảng màu, nghiêng được; dựng trên `bg/field`.

## API

- `setup(w: int, h: int, pal: int, turn: int, slant: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `pal` neon|ocean|fire|rainbow|gold|sunset (5) bảng màu, `turn` 16..192 (64) px mỗi vòng màu, `slant` -16..16 (6) độ nghiêng (px / 4 hàng), `period` 0..60000 (6000) chu kỳ (ms, 0 = đứng).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/stripes";
function init() { setup(cv.w, cv.h, 5, 64, 6, 6000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-stripes.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 1536 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 27 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
