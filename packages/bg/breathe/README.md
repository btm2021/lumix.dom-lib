# bg/breathe 0.1.0

Chấm thở: lưới chấm sáng tối lan thành sóng chéo; tông xanh lơ, hổ phách hoặc tím.

## API

- `Tone`
- `setup(w: int, h: int, tonev: int, pitchv: int, dotv: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `tone` cyan|amber|violet (0) tông màu, `pitch` 8..24 (12) khoảng cách chấm (px), `dot` 2..6 (3) cỡ chấm (px), `period` 1000..10000 (4000) chu kỳ thở (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/breathe";
function init() { setup(cv.w, cv.h, 0, 12, 3, 4000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-breathe.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 156 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 7.9 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
