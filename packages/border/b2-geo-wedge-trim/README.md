# border/b2-geo-wedge-trim 0.1.0

Các nêm trượt vào hốc nông hai chiều, chừa một tam giác tối phía sau. Thân nêm hiện ba bậc khi vào sâu nhất.

Hợp logo có nét chéo; giữ mặt giữa trống.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 7800), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-geo-wedge-trim";
function init() { setup(cv.w, cv.h, 7800, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-geo-wedge-trim.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
