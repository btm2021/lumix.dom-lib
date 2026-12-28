# border/b2-nature-solar-prominence 0.1.0

Các vòng lửa nổi lên thành từng cặp từ điểm tối, vươn về dải trong rồi co về mép. Điểm sáng bám ở đỉnh mỗi cung, không quay tròn như hiệu ứng sao chổi.

Chọn cho biển trong chủ đề vũ trụ. Sắc cam mặc định phù hợp với chữ kem hay trắng ấm.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 6800), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-solar-prominence";
function init() { setup(cv.w, cv.h, 6800, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-solar-prominence.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
