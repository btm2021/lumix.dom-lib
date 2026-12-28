# border/shine 0.1.0

Ánh kim: một vệt sáng 4 nấc quét một vòng quanh khung mờ như ánh phản chiếu trên kim loại, nghỉ khoảng nửa vòng rồi quét lại. Mặc định vàng.

## API

- `setup(w: int, h: int, g: int, thick: int, width: int, speed: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (gold) Màu sáng, `thick` 1..3 (2) Độ dày (px), `width` 3..16 (6) Độ rộng lõi (px), `speed` 20..200 (70) Tốc độ (px/s).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/shine";
function init() { setup(cv.w, cv.h, 0, 2, 6, 70); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-shine.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 98 | 1936 B | 3980 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
