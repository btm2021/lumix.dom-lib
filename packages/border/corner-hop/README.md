# border/corner-hop 0.1.0

Bốn góc khung là bốn dấu ngoặc chữ L; góc sáng nhất nhảy lần lượt theo chiều kim đồng hồ, góc vừa rời đi mờ dần từng nấc. Có đường khung rất mờ nối các góc.

## API

- `setup(w: int, h: int, g: int, armv: int, thick: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (red) Màu sáng, `arm` 4..24 (12) Độ dài cạnh góc (px), `thick` 1..3 (2) Độ dày (px), `period` 300..3000 (800) Nhịp nhảy (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/corner-hop";
function init() { setup(cv.w, cv.h, 1, 12, 2, 800); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-corner-hop.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 56 | 1936 B | 7524 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
