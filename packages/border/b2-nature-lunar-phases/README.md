# border/b2-nature-lunar-phases 0.1.0

Tám vầng trăng lần lượt đổi pha. Mỗi pha đẩy đường ranh sáng qua một đĩa nhỏ, rồi thu dần thành lưỡi liềm; cạnh dưới phản chiếu bằng nét ngắn.

Hợp biển trang trí đêm. Pha trăng chỉ là hoạt cảnh, không dùng làm lịch hay dữ liệu âm lịch.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 10100), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-lunar-phases";
function init() { setup(cv.w, cv.h, 10100, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-lunar-phases.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
