# bg/skyline 0.1.0

Đường chân trời thành phố về đêm: toà nhà đen trên nền trời chia dải, cửa sổ bật tắt dần, đèn báo đỏ trên nóc; 3 tông.

## API

- `Tone`
- `setup(w: int, h: int, tonev: int, lit: int, lifev: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `tone` navy|dusk|teal (0) tông màu, `lit` 10..70 (40) tỉ lệ cửa sổ sáng (%), `life` 300..5000 (1000) nhịp bật tắt (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/skyline";
function init() { setup(cv.w, cv.h, 0, 40, 1000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-skyline.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 1470 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 2.8 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
