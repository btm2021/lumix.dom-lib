# border/rainbow 2.0.0

2.0.0: viền gradient chạy quanh: bánh màu 24 hằng (`Wheel`: rainbow, gold, ice, fire) quay theo chu kỳ.

## API

- `Wheel`
- `setup(w: int, h: int, thick: int, segv: int, period: int, wheelv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `thick` 1..4 (2) độ dày (px), `segv` 4..64 (16) độ dài đoạn màu (px), `period` 500..60000 (3000) chu kỳ (ms), `wheel` rainbow|gold|ice|fire (0) dải màu.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/rainbow";
function init() { setup(cv.w, cv.h, 2, 16, 3000, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-rainbow.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 15.9 | 128 | 125 lệnh/khung tb, 910 tối đa; RAM VM 13872 B, display processor 14320 B |
| rt2 (run.py, fxplay) | 285 | 2145 | .pdom cả cảnh 9811 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
