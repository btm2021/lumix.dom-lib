# border/b2-nature-fiddlehead-release 0.1.0

Chồi dương xỉ mở đầu bằng đầu cuộn, sau đó thân vươn lên và hai lá nhỏ xuất hiện. Những cặp đối diện mở lệch nhau để khung không chớp đều.

Đặt cho chủ đề cây rừng. Khác viền giá băng, chồi giữ nguyên màu lá và đổi hình do ngọn cuộn mở ra.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 10400), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-fiddlehead-release";
function init() { setup(cv.w, cv.h, 10400, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-fiddlehead-release.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
