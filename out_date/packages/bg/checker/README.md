# bg/checker 0.1.0

Bàn cờ ô màu: hai ô kề nhau lệch nửa vòng màu, thêm sóng chéo; dựng trên `bg/field`.

## API

- `setup(w: int, h: int, pal: int, cell: int, spread: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `pal` neon|ocean|fire|rainbow|gold|sunset (4) bảng màu, `cell` 4..32 (12) cỡ ô (px), `spread` 0..32 (8) độ lệch chéo, `period` 0..60000 (6000) chu kỳ (ms, 0 = đứng).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/checker";
function init() { setup(cv.w, cv.h, 4, 12, 8, 6000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-checker.dom`, 1000 khung 16 ms, đo bằng `packages/TESTS/run.py` / `dpv_play` (runtime dp của card trên máy, 2026-12-17):

| | giá trị |
|---|---|
| bước VM tối đa mỗi khung | 1056 |
| thời gian mỗi khung tb (VM + dp_render, máy dev) | 9 µs |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (chọn bằng enum), `draw()` bắt đầu từ canvas đen và chỉ chạy lại khi trạng thái nó đọc đổi.
