# border/b2-nature-germination 0.1.0

Hạt nảy mầm thành thân và hai lá nhỏ. Các ô mọc lần lượt: hạt dưới đất, thân non, lá mở rồi gập về để khởi động lượt sau.

Phù hợp quầy nông sản hoặc bảng chỉ cây giống. Dòng phía dưới có gốc; mép trên mọc hướng vào trung tâm.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 9600), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-germination";
function init() { setup(cv.w, cv.h, 9600, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-germination.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
