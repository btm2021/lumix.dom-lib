# border/corners 0.1.0

Góc sáng: 4 góc chữ L; `pulse` cả 4 thở cùng nhịp, `chase` sáng lần lượt từng góc (tam giác mức).

## API

- `Corners`
- `setup(w: int, h: int, g: int, thick: int, armv: int, modev: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (0) màu sáng, `thick` 1..4 (2) độ dày (px), `arm` 3..64 (12) độ dài cạnh (px), `mode` pulse|chase (0) kiểu, `period` 200..10000 (1200) chu kỳ (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/corners";
function init() { setup(cv.w, cv.h, 0, 2, 12, 0, 1200); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-corners.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 2.5 | 16 | 89 lệnh/khung tb, 265 tối đa; RAM VM 13848 B, display processor 14384 B |
| rt2 (run.py, fxplay) | 190 | 584 | .pdom cả cảnh 7938 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
