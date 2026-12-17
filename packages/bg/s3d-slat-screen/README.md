# bg/s3d-slat-screen 0.1.0

Các lam kiến trúc trượt lệch nhịp, có đường gãy vai và khoảng mở ở giữa. Bảng màu đất đậm vừa phải.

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
import { setup, step, paint } from "bg/s3d-slat-screen";
function init() { setup(cv.w, cv.h, 7800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Kiểm trên card

Mặc định 192 × 64; dùng đối số kích thước canvas để bố trí, không đòi ảnh hay font tải thêm. Chuyển động theo thời gian đã kẹp. Giữ 3000 bước/khung của cảnh, không tăng ngân sách thử.

Cảnh thử: `packages/TESTS/scenes/bg-s3d-slat-screen.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
