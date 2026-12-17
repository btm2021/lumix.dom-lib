# border/xmas 0.1.0

Dây đèn Noel: dây xanh mờ võng thành các nhịp dọc cạnh trên và cạnh dưới, mỗi nhịp treo ba bóng; bóng sáng hai tối hai và mẫu đó dịch một bóng mỗi `period` (bốn pha). Hai cạnh bên là dây thẳng. Bốn bộ màu như `border/bulbs`.

## API

- `enum Pal`
- `setup(w: int, h: int, palv: int, span: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `pal` festive|warm|cool|candy (festive) Bộ màu, `span` 16..48 (24) Độ rộng mỗi nhịp võng (px), `period` 200..2000 (500) Nhịp nhấp nháy (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/xmas";
function init() { setup(cv.w, cv.h, 0, 24, 500); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-xmas.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 235 | 1936 B | 2400 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
