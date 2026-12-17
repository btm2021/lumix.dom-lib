# border/s3d-gate-lock 0.1.0

Bốn khớp khóa trượt ra vào trên hai trục. Khoảng giữa giữ đen để tự đặt chữ, giá, biểu tượng hoặc QR làm lớp trên.

## API

- `setup(w: int, h: int, period: time)`
- `step(dt: time)`
- `paint()`

- Chu kỳ (ms): mặc định 7800; 2400…12000.

## Cách ghép vào cảnh

Đặt canvas trước phần tử cần đọc. Canvas đục, không phải lớp phủ alpha.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/s3d-gate-lock";
function init() { setup(cv.w, cv.h, 7800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Kiểm trên card

Mặc định 192 × 64; dùng đối số kích thước canvas để bố trí, không đòi ảnh hay font tải thêm. Chuyển động theo thời gian đã kẹp. Giữ 3000 bước/khung của cảnh, không tăng ngân sách thử.

Cảnh thử: `packages/TESTS/scenes/border-s3d-gate-lock.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
