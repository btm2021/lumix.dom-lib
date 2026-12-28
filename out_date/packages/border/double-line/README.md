# border/double-line 0.1.0

Hai viền mảnh lồng nhau (cách 1 px): vạch của viền ngoài chạy theo chiều kim đồng hồ, vạch của viền trong chạy ngược lại; mỗi viền một màu.

## API

- `setup(w: int, h: int, g: int, g2: int, dashv: int, speed: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (gold) Màu viền ngoài, `g2` gold|red|green|blue|white|pink|cyan|orange (cyan) Màu viền trong, `dashv` 2..16 (6) Độ dài vạch (px), `speed` -60..60 (14) Tốc độ (px/s).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/double-line";
function init() { setup(cv.w, cv.h, 0, 6, 6, 14); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-double-line.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 247 | 1936 B | 2944 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
