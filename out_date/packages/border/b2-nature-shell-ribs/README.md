# border/b2-nature-shell-ribs 0.1.0

Qua mỗi bản lề, các gân vỏ sò mở dần như chiếc quạt thấp. Những đường gân cong lộ ra từ tâm trước khi hạ xuống về hình khép.

Dùng cho ứng dụng chủ đề biển. Chọn dải kem tuỳ phối hợp với chữ; gân không dùng ảnh thật.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 12000), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-shell-ribs";
function init() { setup(cv.w, cv.h, 12000, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-shell-ribs.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
