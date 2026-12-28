# bg/plasma 0.1.0

Nền plasma: giá trị ô tính một lần lúc `setup` (tổng sin theo hàng + cột), lúc chạy chỉ quay bảng màu.

## API

- `setup(w: int, h: int, pal: int, cell: int, period: int, scale: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `pal` neon|ocean|fire|rainbow|gold|sunset (0) bảng màu, `cell` 2..32 (8) cỡ ô (px), `period` 0..60000 (4000) chu kỳ màu (ms, 0 = đứng), `scale` 1..8 (3) cỡ vệt.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/plasma";
function init() { setup(cv.w, cv.h, 0, 8, 4000, 3); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-plasma.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 473.1 | 1419 | 3192 lệnh/khung tb, 9712 tối đa; RAM VM 15696 B, display processor 14320 B |
| rt2 (run.py, fxplay) | 6808 | 20614 | .pdom cả cảnh 12232 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
