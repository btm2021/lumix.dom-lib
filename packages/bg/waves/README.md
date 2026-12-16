# bg/waves 0.1.0

Nền sóng: dải sóng sin sinh sẵn lúc `setup`, lúc chạy quay bảng màu cho sóng trôi.

## API

- `setup(w: int, h: int, pal: int, cell: int, period: int, amp: int, bands: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `pal` neon|ocean|fire|rainbow|gold|sunset (1) bảng màu, `cell` 2..16 (6) cỡ ô (px), `period` 0..60000 (3000) chu kỳ (ms, 0 = đứng), `amp` 0..32 (6) độ cao sóng (px), `bands` 1..8 (2) số dải.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/waves";
function init() { setup(cv.w, cv.h, 1, 6, 3000, 6, 2); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/bg-waves.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 430.8 | 1332 | 3083 lệnh/khung tb, 9753 tối đa; RAM VM 15696 B, display processor 14320 B |
| rt2 (run.py, fxplay) | 6776 | 21484 | .pdom cả cảnh 11927 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
