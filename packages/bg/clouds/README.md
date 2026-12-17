# bg/clouds 0.1.0

Mây trôi trên bầu trời đêm chia dải, hai lớp xa gần; tông chạng vạng, bình minh hoặc giông.

## API

- `Tone`
- `setup(w: int, h: int, count: int, tonev: int, speed: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 2..8 (5) số đám mây, `tone` dusk|dawn|storm (0) tông màu, `speed` 1..6 (2) tốc độ trôi.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/clouds";
function init() { setup(cv.w, cv.h, 5, 0, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-clouds.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 843 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 1.9 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
