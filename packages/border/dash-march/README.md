# border/dash-march 0.1.0

Viền kiểu "kiến bò" (vùng chọn): nét đứt màu `g` bò quanh viền trên nền khung màu `g2`, nét và khoảng trống dài bằng nhau. Canvas đục, đặt dưới nội dung.

## API

- `setup(w: int, h: int, g: int, g2: int, thick: int, dashv: int, speed: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (gold) Màu nét, `g2` gold|red|green|blue|white|pink|cyan|orange (blue) Màu nền khung, `thick` 1..4 (1) Độ dày (px), `dashv` 2..16 (4) Độ dài nét (px), `speed` -60..60 (12) Tốc độ (px/s, âm = ngược).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/dash-march";
function init() { setup(cv.w, cv.h, 0, 3, 1, 4, 12); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-dash-march.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 170 | 1936 B | 1700 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
