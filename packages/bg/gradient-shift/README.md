# bg/gradient-shift 2.0.0

2.0.0: gradient trôi theo dải dọc/ngang, dựng trên `bg/field` (bảng `Pal`). 1.0.0 nhận màu tự do (card không chạy được màu tham số).

## API

- `setup(w: int, h: int, pal: int, band: int, period: int, vertical: bool)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `pal` neon|ocean|fire|rainbow|gold|sunset (0) bảng màu, `band` 2..32 (8) bề rộng dải (px), `period` 1000..60000 (4000) chu kỳ (ms), `vertical` bool (true) dải dọc.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/gradient-shift";
function init() { setup(cv.w, cv.h, 0, 8, 4000, true); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-gradient-shift.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 271.1 | 809 | 222 lệnh/khung tb, 641 tối đa; RAM VM 14664 B, display processor 14320 B |
| rt2 (run.py, fxplay) | 706 | 2069 | .pdom cả cảnh 10674 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
