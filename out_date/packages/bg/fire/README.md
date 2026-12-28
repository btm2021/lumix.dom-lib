# bg/fire 0.1.0

Nền lửa: ô cao gấp đôi rộng, nhiễu theo seed tất định + dốc nóng từ đáy, sinh sẵn lúc `setup`; chạy bằng quay bảng màu.

## API

- `setup(w: int, h: int, pal: int, cell: int, period: int, rough: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `pal` neon|ocean|fire|rainbow|gold|sunset (2) bảng màu, `cell` 2..16 (4) cỡ ô (px), `period` 500..60000 (1500) chu kỳ (ms), `rough` 0..64 (24) độ nhiễu.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/fire";
function init() { setup(cv.w, cv.h, 2, 4, 1500, 24); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-fire.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 576.8 | 1497 | 4550 lệnh/khung tb, 11896 tối đa; RAM VM 15696 B, display processor 14320 B |
| rt2 (run.py, fxplay) | 10324 | 27040 | .pdom cả cảnh 11842 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
