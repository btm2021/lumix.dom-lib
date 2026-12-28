# border/b2-nature-sand-drift 0.1.0

Các ụ cát thấp bò theo gió. Một số chấm sáng tách khỏi sườn, nhích qua lòng cồn rồi chìm vào ụ kế tiếp.

Dùng quanh chủ đề sa mạc, dã ngoại. Chuyển động cát tạo bằng vệt điểm ảnh, không phủ lên dòng chữ.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 9400), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-sand-drift";
function init() { setup(cv.w, cv.h, 9400, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-sand-drift.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
