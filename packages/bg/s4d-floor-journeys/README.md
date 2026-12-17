# bg/s4d-floor-journeys 0.1.0

Sơ đồ hành lang dạng đường gấp và biển chỉ dẫn tối. Nhịp đèn cho thấy chiều đi mà vẫn đủ yên cho bảng điều hướng.

## API

- `setup(w: int, h: int, period: time)`
- `step(dt: time)`
- `paint()`

- Chu kỳ (ms): mặc định 7500; 2400…12000.

## Cách ghép vào cảnh

Đặt canvas trước phần tử cần đọc. Canvas đục, không phải lớp phủ alpha.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s4d-floor-journeys";
function init() { setup(cv.w, cv.h, 7500ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Kiểm trên card

Mặc định 192 × 64; tỷ lệ theo canvas, không tải ảnh hoặc phông ngoài. Chuyển động theo thời gian đã kẹp. Giữ ngân sách mặc định 3.000 bước của cảnh thử.

Cảnh thử: `packages/TESTS/scenes/bg-s4d-floor-journeys.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
