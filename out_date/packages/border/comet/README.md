# border/comet 0.1.0

Sao chổi chạy quanh viền: đầu sáng nhất, đuôi mờ dần qua 7 nấc. Chọn 1 đến 4 sao chổi cách đều nhau, đuôi dài ngắn tuỳ ý, chạy xuôi hoặc ngược. Có khung mờ ở dưới.

## API

- `setup(w: int, h: int, g: int, thick: int, n: int, tail: int, speed: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (cyan) Màu sáng, `thick` 1..3 (2) Độ dày (px), `n` 1..4 (2) Số sao chổi, `tail` 2..8 (5) Độ dài mỗi nấc đuôi (px), `speed` -120..120 (48) Tốc độ (px/s, âm = ngược).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/comet";
function init() { setup(cv.w, cv.h, 6, 2, 2, 5, 48); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-comet.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 136 | 1936 B | 4536 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
