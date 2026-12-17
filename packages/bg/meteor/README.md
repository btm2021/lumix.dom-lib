# bg/meteor 0.1.0

Sao băng: thỉnh thoảng một vệt sáng mờ dần vụt qua bầu trời đầy sao mờ; tông trắng băng, vàng hoặc xanh lá.

## API

- `Tone`
- `setup(w: int, h: int, tonev: int, freq: int, stars: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `tone` ice|gold|green (0) tông màu, `freq` 1..10 (4) tần suất sao băng, `stars` 0..40 (20) số sao nền.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/meteor";
function init() { setup(cv.w, cv.h, 0, 4, 20); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-meteor.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 78 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 16.7 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
