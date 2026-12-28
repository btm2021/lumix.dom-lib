# border/draw-on 0.1.0

Viền tự vẽ: một ngòi sáng vẽ dần khung theo chiều kim đồng hồ từ góc trên trái, giữ khung đầy đủ một lúc rồi xoá dần cùng chiều, lặp lại. Đường khung chưa vẽ là nét rất mờ.

## API

- `setup(w: int, h: int, g: int, thick: int, speed: int, holdv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (gold) Màu sáng, `thick` 1..3 (2) Độ dày (px), `speed` 20..250 (90) Tốc độ (px/s), `hold` 200..5000 (1000) Giữ khung đầy (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/draw-on";
function init() { setup(cv.w, cv.h, 0, 2, 90, 1000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-draw-on.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 145 | 1936 B | 4568 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
