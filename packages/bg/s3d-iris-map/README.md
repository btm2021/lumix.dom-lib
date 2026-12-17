# bg/s3d-iris-map 0.1.0

Hai vòng khẩu độ hình elip xoay chậm ở góc phải; bố cục ít màu, khoảng trống dành cho chữ nằm bên trái.

## API

- `setup(w: int, h: int, period: time)`
- `step(dt: time)`
- `paint()`

- Chu kỳ (ms): mặc định 9600; 2400…12000.

## Cách ghép vào cảnh

Đặt canvas trước phần tử cần đọc. Canvas đục, không phải lớp phủ alpha.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s3d-iris-map";
function init() { setup(cv.w, cv.h, 9600ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Kiểm trên card

Mặc định 192 × 64; dùng đối số kích thước canvas để bố trí, không đòi ảnh hay font tải thêm. Chuyển động theo thời gian đã kẹp. Giữ 3000 bước/khung của cảnh, không tăng ngân sách thử.

Cảnh thử: `packages/TESTS/scenes/bg-s3d-iris-map.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
