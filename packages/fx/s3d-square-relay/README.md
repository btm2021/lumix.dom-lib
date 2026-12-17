# fx/s3d-square-relay 0.1.0

Ba khối relay theo vòng chữ nhật nhỏ ở giữa. Các bến cố định giúp người xem nhận được hướng vận động trên bảng LED.

## API

- `setup(w: int, h: int, period: time)`
- `step(dt: time)`
- `paint()`

- Chu kỳ (ms): mặc định 5200; 2400…12000.

## Cách ghép vào cảnh

Đặt canvas trước phần tử cần đọc. Canvas đục, không phải lớp phủ alpha.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s3d-square-relay";
function init() { setup(cv.w, cv.h, 5200ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Kiểm trên card

Mặc định 192 × 64; dùng đối số kích thước canvas để bố trí, không đòi ảnh hay font tải thêm. Chuyển động theo thời gian đã kẹp. Giữ 3000 bước/khung của cảnh, không tăng ngân sách thử.

Cảnh thử: `packages/TESTS/scenes/fx-s3d-square-relay.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
