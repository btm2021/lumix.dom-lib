# bg/s3d-radar-schematic 0.1.0

Tia radar quay trong vùng kỹ thuật góc phải. Các mốc cố định không chớp toàn màn, phù hợp nền bảng menu.

## API

- `setup(w: int, h: int, period: time)`
- `step(dt: time)`
- `paint()`

- Chu kỳ (ms): mặc định 8500; 2400…12000.

## Cách ghép vào cảnh

Đặt canvas trước phần tử cần đọc. Canvas đục, không phải lớp phủ alpha.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s3d-radar-schematic";
function init() { setup(cv.w, cv.h, 8500ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Kiểm trên card

Mặc định 192 × 64; dùng đối số kích thước canvas để bố trí, không đòi ảnh hay font tải thêm. Chuyển động theo thời gian đã kẹp. Giữ 3000 bước/khung của cảnh, không tăng ngân sách thử.

Cảnh thử: `packages/TESTS/scenes/bg-s3d-radar-schematic.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
