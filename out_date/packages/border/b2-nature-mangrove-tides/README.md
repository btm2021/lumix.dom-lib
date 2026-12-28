# border/b2-nature-mangrove-tides 0.1.0

Rễ cây ngập mặn tẽ ra thành nhiều chân. Mực nước dâng làm đổi màu gốc và lộ từng chân rễ; các dòng triều ngắn chảy ngang.

Phù hợp chủ đề sông nước. Dải mực nước cách mép dưới không quá 9 px và không lấy dữ liệu thuỷ triều.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 14000), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-mangrove-tides";
function init() { setup(cv.w, cv.h, 14000, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-mangrove-tides.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
