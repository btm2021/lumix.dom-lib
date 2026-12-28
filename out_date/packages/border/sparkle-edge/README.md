# border/sparkle-edge 0.1.0

Những ngôi sao nhỏ lấp lánh ngẫu nhiên dọc viền: mỗi sao sáng dần rồi tắt dần, xong nhảy sang chỗ khác. Khung mờ ở dưới. Dùng `rand` có hạt nên cảnh luôn giống nhau.

## API

- `setup(w: int, h: int, g: int, count: int, size: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (gold) Màu sao, `count` 4..32 (20) Số sao, `size` 1..3 (2) Cỡ sao (px), `period` 400..6000 (1600) Thời gian sống TB (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/sparkle-edge";
function init() { setup(cv.w, cv.h, 0, 20, 2, 1600); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-sparkle-edge.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 105 | 1936 B | 2288 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
