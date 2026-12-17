# border/ticks 0.1.0

Vạch thước kẻ chạy dọc cạnh trên (sang phải) và cạnh dưới (sang trái): vạch ngắn mờ, cứ vài vạch lại có một vạch dài sáng; hai cạnh bên là đường mảnh mờ. Hợp màn hình thời gian, tỉ lệ.

## API

- `setup(w: int, h: int, g: int, speed: int, gapv: int, every: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (white) Màu sáng, `speed` -60..60 (12) Tốc độ (px/s), `gap` 4..16 (8) Khoảng cách vạch (px), `every` 2..10 (5) Vạch dài mỗi N vạch.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/ticks";
function init() { setup(cv.w, cv.h, 4, 12, 8, 5); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-ticks.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 107 | 1936 B | 1580 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
