# border/b2-geo-terrace-rails 0.1.0

Ba cấp bậc thẳng đổi độ sâu từng đoạn. Đèn bám lan can ngoài khi bậc dâng và trao cho làn trong khi bậc lùi.

Tạo nhịp bậc rõ cho thông tin theo hàng.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 7300), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-geo-terrace-rails";
function init() { setup(cv.w, cv.h, 7300, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-geo-terrace-rails.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
