# bg/starfield 0.1.0

Sao bay từ tâm ra (chiều sâu), sao gần vẽ 2x2. Mỗi khung xoá điểm cũ rồi vẽ điểm mới.

## API

- `setup(w: int, h: int, count: int, speed: int, tintv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..64 (48) số sao, `speed` 1..20 (6) tốc độ, `tint` white|warm|cold (0) màu sao.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/starfield";
function init() { setup(cv.w, cv.h, 48, 6, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-starfield.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 240 | 240 | 4113 lệnh/khung tb, 4599 tối đa; RAM VM 15768 B, display processor 14320 B |
| rt2 (run.py, fxplay) | 7236 | 8369 | .pdom cả cảnh 4874 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
