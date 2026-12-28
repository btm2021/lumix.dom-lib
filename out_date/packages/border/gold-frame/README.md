# border/gold-frame 0.1.0

Khung vàng sang (hợp Tết, khai trương): hai đường viền mảnh cách nhau 2 px, bốn góc có "đinh" vuông 5 px rỗng ruột, và một vệt sáng chạy chậm trên đường ngoài. Đổi màu `g` thành đỏ/xanh nếu thích.

## API

- `setup(w: int, h: int, g: int, speed: int, studsv: bool)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (gold) Màu khung, `speed` 0..120 (40) Tốc độ vệt sáng (px/s, 0 = tắt), `studs` true|false (true) Đinh ở góc.

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/gold-frame";
function init() { setup(cv.w, cv.h, 0, 40, true); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-gold-frame.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 93 | 1936 B | 3912 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.
