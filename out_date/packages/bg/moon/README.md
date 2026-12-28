# bg/moon 0.1.0

Ánh trăng: trăng đi vòng cung chậm qua bầu trời đêm, quầng sáng mờ, vài ngôi sao lấp lánh; 3 tông.

## API

- `Tone`
- `setup(w: int, h: int, tonev: int, period: int, radius: int, stars: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `tone` silver|gold|teal (0) tông màu, `period` 20000..300000 (90000) chu kỳ qua trời (ms), `radius` 4..12 (8) bán kính trăng (px), `stars` 0..24 (14) số sao.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/moon";
function init() { setup(cv.w, cv.h, 0, 90000, 8, 14); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-moon.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 222 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 4.3 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
