# border/b2-nature-glacial-cracks 0.1.0

Các mảng băng lạnh chẻ thành đường rạn xiên. Chạc phụ chớp nhè nhẹ khi đường rạn chạm đến, rồi đóng băng lại từ phần đầu.

Dùng với chữ trắng ấm để phân biệt các nét băng xanh lam. Vệt rạn kéo theo các chu kỳ lệch nhau, không nháy cả khung.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 11600), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-glacial-cracks";
function init() { setup(cv.w, cv.h, 11600, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-glacial-cracks.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
