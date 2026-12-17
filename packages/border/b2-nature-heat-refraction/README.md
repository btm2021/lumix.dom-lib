# border/b2-nature-heat-refraction 0.1.0

Vệt ngang mấp mô như nhìn qua hơi nóng. Hình phản chiếu trễ, lệch theo hướng ngược ở dải trong; không dùng hiệu ứng mờ hay lọc ảnh.

Dùng cho chủ đề bếp, nướng hoặc ngày nắng. Giảm nhịp bằng chu kỳ dài nếu chữ di chuyển nhanh.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 8800), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-heat-refraction";
function init() { setup(cv.w, cv.h, 8800, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-heat-refraction.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
