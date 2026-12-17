# border/converge 0.1.0

Hai sao chổi xuất phát từ giữa cạnh trên, chạy ngược chiều nhau quanh khung và gặp nhau ở giữa cạnh dưới; lúc gặp cả khung bừng sáng rồi tắt dần trong 1 s, sau đó lặp lại.

## API

- `setup(w: int, h: int, g: int, thick: int, tail: int, speed: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (cyan) Màu sáng, `thick` 1..3 (2) Độ dày (px), `tail` 2..8 (5) Độ dài mỗi nấc đuôi (px), `speed` 20..120 (70) Tốc độ (px/s).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/converge";
function init() { setup(cv.w, cv.h, 6, 2, 5, 70); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-converge.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 166 | 1936 B | 10844 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
