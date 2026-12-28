# bg/matrix 0.1.0

Ma trận chữ rơi: ≤ 16 cột, vệt 4 chữ (đầu sáng, đuôi tối dần), chữ chọn tất định. Vẽ bằng `text()` (≤ 64 lớp chữ).

## API

- `setup(w: int, h: int, cols: int, speed: int, tonev: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `cols` 1..16 (16) số cột, `speed` 1..10 (4) tốc độ, `tone` green|gold|blue (0) màu.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/matrix";
function init() { setup(cv.w, cv.h, 16, 4, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-matrix.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 529 | 791 | 1877 lệnh/khung tb, 2387 tối đa; RAM VM 14144 B, display processor 39920 B |
| rt2 (run.py, fxplay) | 4264 | 5700 | .pdom cả cảnh 5043 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
