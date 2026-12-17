# border/checker 0.1.0

Viền ô vuông xen màu như cờ đua: hai hàng ô, hàng trong lệch nửa chu kỳ so với hàng ngoài, ô màu `g` trên nền `g2`, trượt chậm quanh khung. Mặc định đỏ trắng; ô vuông 2 đến 4 px.

## API

- `setup(w: int, h: int, g: int, g2: int, sqv: int, speed: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (red) Màu ô, `g2` gold|red|green|blue|white|pink|cyan|orange (white) Màu nền ô, `sq` 2..4 (2) Cạnh ô vuông (px), `speed` -40..40 (10) Tốc độ (px/s, âm = ngược).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/checker";
function init() { setup(cv.w, cv.h, 1, 4, 2, 10); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-checker.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 644 | 1936 B | 2484 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
