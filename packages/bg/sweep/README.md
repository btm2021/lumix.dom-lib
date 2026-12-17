# bg/sweep 0.1.0

Quét sáng: một dải sáng mềm có đuôi mờ dần quét chậm qua nền tối nhuốm màu, như máy quét; tông xanh lơ, xanh lá hoặc hổ phách.

## API

- `Tone`
- `Axis`
- `setup(w: int, h: int, tonev: int, period: int, width: int, axisv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `tone` cyan|green|amber (0) tông màu, `period` 1500..20000 (5000) chu kỳ quét (ms), `width` 4..32 (16) độ dài đuôi (px), `axis` down|right (0) hướng quét.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/sweep";
function init() { setup(cv.w, cv.h, 0, 5000, 16, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-sweep.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 994 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 7.1 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
