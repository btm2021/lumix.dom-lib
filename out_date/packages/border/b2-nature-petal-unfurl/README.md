# border/b2-nature-petal-unfurl 0.1.0

Từng nụ trên viền mở năm cánh từ tâm, xoay nhẹ rồi khép thành nụ. Mỗi bông lệch nhịp nên lúc nào cũng có hình, không tắt cả khung.

Hợp biển hoa, mỹ phẩm và sự kiện mùa xuân. Phần cánh lớn nhất cao chưa đầy 9 px.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 9100), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-petal-unfurl";
function init() { setup(cv.w, cv.h, 9100, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-petal-unfurl.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
