# border/b2-nature-vine-tendrils 0.1.0

Dây leo bám tại từng mấu cố định. Tua vươn ra thành nét cong rồi quấn lại, hai cụm liền nhau quay móc ngược chiều.

Hợp biển sân vườn hoặc quầy hoa. Dùng sau chữ sáng, không nhầm với hình nền lá toàn bảng.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 10800), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-vine-tendrils";
function init() { setup(cv.w, cv.h, 10800, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-vine-tendrils.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
