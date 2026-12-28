# border/heartbeat 0.1.0

Viền nhịp tim: hai nhịp đập liền nhau (nhịp to rồi nhịp nhỏ) cả độ sáng lẫn độ dày, sau đó nghỉ, lặp lại. Mặc định màu đỏ, 1,4 s một nhịp.

## API

- `setup(w: int, h: int, g: int, thick: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (red) Màu sáng, `thick` 1..3 (2) Độ dày nền (px), `period` 700..4000 (1400) Chu kỳ (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/heartbeat";
function init() { setup(cv.w, cv.h, 1, 2, 1400); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-heartbeat.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 96 | 1936 B | 3656 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
