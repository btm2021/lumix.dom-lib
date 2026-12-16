# border/blink 0.1.0

Viền nhấp nháy: `blink` bật/tắt theo duty, `pulse` thở 8 mức, `alternate` hai cặp cạnh thay nhau.

## API

- `Blink`
- `setup(w: int, h: int, g: int, thick: int, modev: int, period: int, dutyv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (0) màu sáng, `thick` 1..4 (2) độ dày (px), `mode` blink|pulse|alternate (0) kiểu, `period` 100..10000 (1000) chu kỳ (ms), `duty` 5..95 (50) % thời gian sáng.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/blink";
function init() { setup(cv.w, cv.h, 0, 2, 1, 1000, 50); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-blink.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 14.7 | 66 | 40 lệnh/khung tb, 112 tối đa; RAM VM 13840 B, display processor 14384 B |
| rt2 (run.py, fxplay) | 82 | 254 | .pdom cả cảnh 6897 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
