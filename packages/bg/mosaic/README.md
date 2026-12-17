# bg/mosaic 0.1.0

Tranh ghép ô màu: gradient ngang cộng nhiễu theo seed, màu quay chậm; dựng trên `bg/field`.

## API

- `setup(w: int, h: int, pal: int, cell: int, spread: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `pal` neon|ocean|fire|rainbow|gold|sunset (1) bảng màu, `cell` 4..32 (8) cỡ ô (px), `spread` 0..255 (64) độ nhiễu, `period` 0..60000 (8000) chu kỳ (ms, 0 = đứng).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/mosaic";
function init() { setup(cv.w, cv.h, 1, 8, 64, 8000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-mosaic.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 1121 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 51.9 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
