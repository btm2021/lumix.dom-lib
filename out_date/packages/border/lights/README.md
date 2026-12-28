# border/lights 0.1.0

Đèn đuổi quanh viền: bóng cách đều, mỗi bóng thứ ba sáng, dời một bóng mỗi nhịp.

## API

- `setup(w: int, h: int, g: int, size: int, gap: int, period: int, reverse: bool)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (0) màu sáng, `size` 1..4 (2) cỡ bóng (px), `gap` 4..32 (8) khoảng cách (px), `period` 40..2000 (150) nhịp (ms), `reverse` bool (false) chạy ngược.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/lights";
function init() { setup(cv.w, cv.h, 0, 2, 8, 150, false); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-lights.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 13.7 | 129 | 190 lệnh/khung tb, 1675 tối đa; RAM VM 14912 B, display processor 14384 B |
| rt2 (run.py, fxplay) | 327 | 2975 | .pdom cả cảnh 8285 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
