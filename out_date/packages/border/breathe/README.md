# border/breathe 0.1.0

Viền "thở": độ dày tăng từ 1 px tới mức tối đa và độ sáng tăng dần, rồi lùi lại; mỗi nhịp thở vài giây. Khác `border/blink` ở chỗ dày lên chứ không chỉ sáng lên.

## API

- `setup(w: int, h: int, g: int, tmax_: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (blue) Màu sáng, `tmax` 2..5 (3) Độ dày tối đa (px), `period` 1500..12000 (4000) Chu kỳ (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/breathe";
function init() { setup(cv.w, cv.h, 3, 3, 4000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-breathe.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 96 | 1936 B | 3632 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
