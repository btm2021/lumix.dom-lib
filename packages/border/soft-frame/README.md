# border/soft-frame 0.1.0

Khung bo góc mềm: bốn đường lồng nhau mờ - sáng - vừa - rất mờ tạo quầng sáng, góc cắt chéo bo tròn (bán kính 1 đến 8 px), cả khung "thở" nhẹ lên xuống một nấc sáng. Hợp làm khung cho bảng giá, tên cửa hàng.

## API

- `setup(w: int, h: int, g: int, radv: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (gold) Màu sáng, `rad` 1..8 (4) Bán kính góc (px), `period` 2000..12000 (5000) Chu kỳ thở (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/soft-frame";
function init() { setup(cv.w, cv.h, 0, 4, 5000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-soft-frame.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 182 | 1936 B | 7012 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
