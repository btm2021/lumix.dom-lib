# border/bulbs 0.1.0

Viền bóng đèn tròn như bảng hiệu: bóng 3 đến 5 px (bo góc) đặt đều dọc khung trên một sợi dây mảnh, bốn màu của bộ màu xen kẽ và dịch đi một bóng mỗi nhịp. Bốn bộ màu: festive, warm, cool, candy.

## API

- `enum Pal`
- `setup(w: int, h: int, palv: int, size: int, gap: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `pal` festive|warm|cool|candy (festive) Bộ màu, `size` 3..5 (3) Cỡ bóng (px), `gap` 6..24 (10) Khoảng cách (px), `period` 150..3000 (600) Nhịp đổi màu (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/bulbs";
function init() { setup(cv.w, cv.h, 0, 3, 10, 600); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-bulbs.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 188 | 1936 B | 1220 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
