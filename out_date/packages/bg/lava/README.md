# bg/lava 0.1.0

Đèn dung nham: các khối sáng mềm nổi lên chìm xuống rất chậm, lõi sáng hơn viền; tông lửa, xanh ngọc hoặc hồng.

## API

- `Tone`
- `setup(w: int, h: int, count: int, tonev: int, period: int, size: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 2..6 (4) số khối, `tone` lava|aqua|pink (0) tông màu, `period` 8000..60000 (24000) chu kỳ (ms), `size` 8..24 (18) cỡ khối (px).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/lava";
function init() { setup(cv.w, cv.h, 4, 0, 24000, 18); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-lava.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 344 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 58.4 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
