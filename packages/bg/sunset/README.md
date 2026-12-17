# bg/sunset 0.1.0

Hoàng hôn trên biển: bầu trời chia dải, mặt trời chìm rồi mọc chậm, vệt phản chiếu lung linh; 3 tông.

## API

- `Tone`
- `setup(w: int, h: int, tonev: int, period: int, radius: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `tone` sunset|dusk|dawn (0) tông màu, `period` 8000..120000 (40000) chu kỳ lên xuống (ms), `radius` 3..12 (8) bán kính mặt trời (px).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/sunset";
function init() { setup(cv.w, cv.h, 0, 40000, 8); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-sunset.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 839 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 10.9 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
