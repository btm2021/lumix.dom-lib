# border/b2-geo-cross-vault 0.1.0

Hai gân giao nhau thành chữ X thấp. Nét ở trên đổi theo điểm giao chạy qua, tạo nhịp trần cuốn cạnh biển.

Đường viền đậm vừa phải, dễ đọc với chữ nhỏ.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 8700), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-geo-cross-vault";
function init() { setup(cv.w, cv.h, 8700, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-geo-cross-vault.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
