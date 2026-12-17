# bg/ripple 0.1.0

Vòng sóng lan từ giữa nền theo bảng màu, hình thoi hoặc vuông; dựng trên `bg/field`.

## API

- `setup(w: int, h: int, pal: int, gap: int, shape: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `pal` neon|ocean|fire|rainbow|gold|sunset (1) bảng màu, `gap` 8..96 (24) px mỗi vòng màu, `shape` diamond|square (0) dạng vòng, `period` 0..60000 (5000) chu kỳ (ms, 0 = đứng).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/ripple";
function init() { setup(cv.w, cv.h, 1, 24, 0, 5000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-ripple.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 1536 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 33.8 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
