# bg/grid 0.1.0

Lưới: đường kẻ mảnh với điểm giao sáng, trôi chậm theo đường chéo; tông xanh lơ, tím hồng hoặc xanh lá.

## API

- `Tone`
- `setup(w: int, h: int, tonev: int, gapv: int, speed: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `tone` cyan|magenta|green (0) tông màu, `gap` 8..32 (16) ô lưới (px), `speed` -10..10 (3) tốc độ trôi (âm = ngược).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/grid";
function init() { setup(cv.w, cv.h, 0, 16, 3); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-grid.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 224 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 6.6 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
