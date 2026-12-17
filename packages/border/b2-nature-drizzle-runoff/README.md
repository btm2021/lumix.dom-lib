# border/b2-nature-drizzle-runoff 0.1.0

Hạt mưa dồn xuống hai rãnh bên, nhập vào nhau trước khi tới mép dưới. Vệt ngắn trên thành rãnh lùi dần; vòng gợn hiện ra ở hai điểm thoát.

Dùng cho biển cần cảm giác mưa nhẹ. Không phủ mưa lên nội dung; vòng gợn chỉ ở đáy.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 8200), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-drizzle-runoff";
function init() { setup(cv.w, cv.h, 8200, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-drizzle-runoff.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
