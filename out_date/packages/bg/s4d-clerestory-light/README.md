# bg/s4d-clerestory-light 0.1.0

Ánh sáng từ cửa sổ cao xiên thành vệt bậc ở nền; tông mát để dễ đọc chữ trắng.

## API

- `setup(w: int, h: int, period: time)`
- `step(dt: time)`
- `paint()`

- Chu kỳ (ms): mặc định 8700; 2400…12000.

## Cách ghép vào cảnh

Đặt canvas trước phần tử cần đọc. Canvas đục, không phải lớp phủ alpha.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s4d-clerestory-light";
function init() { setup(cv.w, cv.h, 8700ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Kiểm trên card

Mặc định 192 × 64; tỷ lệ theo canvas, không tải ảnh hoặc phông ngoài. Chuyển động theo thời gian đã kẹp. Giữ ngân sách mặc định 3.000 bước của cảnh thử.

Cảnh thử: `packages/TESTS/scenes/bg-s4d-clerestory-light.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
