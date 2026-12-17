# bg/bokeh 0.1.0

Bokeh: các đĩa sáng mờ trôi lên chậm và thở sáng tối trên nền đen; tông ấm, lạnh hoặc hồng.

## API

- `Tone`
- `setup(w: int, h: int, count: int, tonev: int, speed: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 3..16 (10) số đĩa, `tone` warm|cool|rose (0) tông màu, `speed` 1..10 (3) tốc độ trôi.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/bokeh";
function init() { setup(cv.w, cv.h, 10, 0, 3); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-bokeh.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 246 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 14.2 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
