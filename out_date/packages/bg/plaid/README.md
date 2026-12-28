# bg/plaid 0.1.0

Vải caro dệt: dải ngang dọc đan nhau theo bảng màu, quay chậm; dựng trên `bg/field`.

## API

- `setup(w: int, h: int, pal: int, turn: int, cell: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `pal` neon|ocean|fire|rainbow|gold|sunset (0) bảng màu, `turn` 8..96 (32) px mỗi ô dệt, `cell` 2..8 (6) cỡ ô trường (px), `period` 0..60000 (7000) chu kỳ (ms, 0 = đứng).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/plaid";
function init() { setup(cv.w, cv.h, 0, 32, 6, 7000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-plaid.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 1375 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 50.1 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
