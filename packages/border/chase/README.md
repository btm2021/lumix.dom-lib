# border/chase 2.0.0

2.0.0: viền vạch chạy: khung mờ (mức 1) + vạch sáng (mức 7) đi quanh viền; `draw()` chỉ chạy khi vạch dời đủ 1 px.

## API

- `setup(w: int, h: int, g: int, thick: int, dashv: int, speed: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (0) màu sáng, `thick` 1..4 (1) độ dày (px), `dashv` 2..32 (6) độ dài vạch (px), `speed` -20..20 (8) tốc độ.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/chase";
function init() { setup(cv.w, cv.h, 0, 1, 6, 8); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-chase.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 62.4 | 126 | 438 lệnh/khung tb, 874 tối đa; RAM VM 13872 B, display processor 14320 B |
| rt2 (run.py, fxplay) | 1366 | 2757 | .pdom cả cảnh 9306 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
