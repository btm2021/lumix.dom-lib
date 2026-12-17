# bg/fireflies 0.1.0

Đom đóm: các đốm sáng lang thang chậm và chớp tắt trên nền đen; tông vàng xanh, hổ phách hoặc xanh lơ.

## API

- `Tone`
- `setup(w: int, h: int, count: int, tonev: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 3..16 (12) số đom đóm, `tone` lime|amber|cyan (0) tông màu.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/fireflies";
function init() { setup(cv.w, cv.h, 12, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-fireflies.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 42 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 11 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
