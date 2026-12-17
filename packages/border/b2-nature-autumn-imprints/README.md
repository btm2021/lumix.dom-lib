# border/b2-nature-autumn-imprints 0.1.0

Lá dẹt hạ dần xuống mép như được ép vào một dải trang trí. Khi lá áp sát, đường gân hiện rõ; lá đổi dáng trước khi nhấc lên.

Phù hợp biển theo mùa thu. Đây là dải dấu lá có gân, không phải hạt lá rơi phủ toàn tấm.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 11800), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-autumn-imprints";
function init() { setup(cv.w, cv.h, 11800, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-autumn-imprints.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
