# bg/pond 0.1.0

Mưa nhẹ trên mặt ao: các vòng sóng bầu dục lan rộng rồi mờ dần trên nền nước tối; tông xanh nước, tím hoặc xanh lá.

## API

- `Tone`
- `setup(w: int, h: int, tonev: int, rain: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `tone` aqua|violet|green (0) tông màu, `rain` 1..10 (3) mật độ giọt mưa.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/pond";
function init() { setup(cv.w, cv.h, 0, 3); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-pond.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 845 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 5.9 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
