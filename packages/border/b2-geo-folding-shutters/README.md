# border/b2-geo-folding-shutters 0.1.0

Các cánh chớp gập vào trong, lộ ô thụt sau khung. Nếp trên cánh đổi mặt nghiêng; không liên quan kích hoạt cảm biến.

Đặt dọc mép biển cửa hàng hoặc xưởng nội thất.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 9600), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-geo-folding-shutters";
function init() { setup(cv.w, cv.h, 9600, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-geo-folding-shutters.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
