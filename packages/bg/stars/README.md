# bg/stars 2.0.0

2.0.0: trời sao trôi ngang 3 lớp (gần nhanh và sáng hơn), một phần tám số sao nhấp nháy. Màu sao `Tint`, trời `Sky` (black: xoá điểm cũ thay vì `clear`, rẻ nhất).

## API

- `Sky`
- `Tint`
- `setup(w: int, h: int, count: int, tintv: int, skyv: int, speedv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..64 (40) số sao, `tint` white|warm|cold (0) màu sao, `sky` black|night|navy (0) nền trời, `speedv` -10..10 (-2) tốc độ trôi.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/stars";
function init() { setup(cv.w, cv.h, 40, 0, 0, -2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-stars.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 197.5 | 200 | 2003 lệnh/khung tb, 2044 tối đa; RAM VM 15520 B, display processor 14320 B |
| rt2 (run.py, fxplay) | 3122 | 3195 | .pdom cả cảnh 4420 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
