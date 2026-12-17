# border/b2-nature-harvest-wheat 0.1.0

Những bông lúa trên dải mép nghiêng theo đợt gió. Các hạt ở hai bên thân đung đưa theo chiều cong; mỗi khóm có biên độ riêng.

Dùng cho cửa hàng ngũ cốc hoặc dịp mùa gặt. Khung vàng sẫm không át chữ trắng ở giữa.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 7600), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-harvest-wheat";
function init() { setup(cv.w, cv.h, 7600, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-harvest-wheat.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
