# border/b2-nature-swell-foam 0.1.0

Sóng dâng lên thành sườn xanh rồi vỡ thành đốm bọt trắng kéo lùi. Dải trên chỉ có vệt mảnh lặp chậm như phản sáng ở xa.

Hợp biển giải khát mùa hè. Dùng chữ sáng; viền phía đáy có chuyển động nhiều hơn ba cạnh kia.

## API

- `setup(w: int, h: int, period: int, theme: int)` trong `init()`: kích thước canvas, chu kỳ 3.600–18.000 ms (mặc định 11200), bảng màu 0 nguyên bản, 1 hổ phách hoặc 2 băng lam.
- `step(dt: time)` trong `update(dt)`: giới hạn bước thời gian ở 100 ms.
- `paint()` trong `draw()`: vẽ lên canvas đen đục. Đặt canvas **trước** chữ và hình, chừa 10 px mép.

## Ví dụ

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-nature-swell-foam";
function init() { setup(cv.w, cv.h, 11200, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-nature-swell-foam.dom`. Không cần ảnh, font, cảm biến hay kết nối mạng.
