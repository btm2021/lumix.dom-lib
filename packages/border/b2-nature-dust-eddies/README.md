# border/b2-nature-dust-eddies 0.1.0

Các xoáy bụi dựng một cột nhỏ, cuốn các vệt lệch ngang rồi đánh rơi thành đuôi thấp. Mỗi cụm đi chậm ngang cạnh, không phủ khu vực nội dung.

Dùng cho chủ đề thời tiết khô. Nền viền tối để đuôi bụi không cạnh tranh với chữ.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 9800), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-dust-eddies";
function init() { setup(cv.w, cv.h, 9800, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-dust-eddies.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
