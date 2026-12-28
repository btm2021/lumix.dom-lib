# border/neon-tube 0.1.0

Viền ống neon 3 px (lõi sáng, hai bên quầng mờ) sáng ổn định; mỗi vài giây chập chờn nhẹ khoảng 0,8 s rồi sáng lại. Không chớp gắt.

## API

- `setup(w: int, h: int, g: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (pink) Màu neon, `period` 2000..20000 (7000) Chu kỳ chập chờn (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/neon-tube";
function init() { setup(cv.w, cv.h, 5, 7000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-neon-tube.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 98 | 1936 B | 9996 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
