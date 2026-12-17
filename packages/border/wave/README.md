# border/wave 0.1.0

Viền sóng: độ sáng dọc khung lên xuống như một gợn sóng chạy quanh viền (khúc 8 px, 7 mức sáng, không bao giờ tắt hẳn). Chọn bước sóng và tốc độ.

## API

- `setup(w: int, h: int, g: int, thick: int, wlen: int, speed: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (cyan) Màu sáng, `thick` 1..4 (2) Độ dày (px), `wlen` 32..256 (96) Bước sóng (px), `speed` -80..80 (30) Tốc độ (px/s, âm = ngược).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/wave";
function init() { setup(cv.w, cv.h, 6, 2, 96, 30); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-wave.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 192 | 1936 B | 4064 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
