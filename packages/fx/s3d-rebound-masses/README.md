# fx/s3d-rebound-masses 0.1.0

Ba quả nặng treo theo ba pha, nhìn rõ dây và vị trí quả lắc. Tốc độ chậm tránh nhấp nháy ở tấm thấp độ phân giải.

## API

- `setup(w: int, h: int, period: time)`
- `step(dt: time)`
- `paint()`

- Chu kỳ (ms): mặc định 6600; 2400…12000.

## Cách ghép vào cảnh

Đặt canvas trước phần tử cần đọc. Canvas đục, không phải lớp phủ alpha.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s3d-rebound-masses";
function init() { setup(cv.w, cv.h, 6600ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Kiểm trên card

Mặc định 192 × 64; dùng đối số kích thước canvas để bố trí, không đòi ảnh hay font tải thêm. Chuyển động theo thời gian đã kẹp. Giữ 3000 bước/khung của cảnh, không tăng ngân sách thử.

Cảnh thử: `packages/TESTS/scenes/fx-s3d-rebound-masses.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
