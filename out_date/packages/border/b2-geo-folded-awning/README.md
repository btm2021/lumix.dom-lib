# border/b2-geo-folded-awning 0.1.0

Dải mái hiên xếp nếp mở xuống từng nhịp, đầu mỗi nếp sang tông ấm rồi rút lại. Mép dưới có gờ phản chiếu mảnh hơn.

Hợp biển quán nhỏ và tiệm ngoài phố.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 9700), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-geo-folded-awning";
function init() { setup(cv.w, cv.h, 9700, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-geo-folded-awning.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
