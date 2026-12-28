# fx/s4d-conservation-tray 0.1.0

Các khay cách điệu trượt vào trường soi. Dải nhãn nhìn rõ ở độ phân giải thấp, phù hợp sự kiện trưng bày kỹ thuật.

## API

- `setup(w: int, h: int, period: time)`
- `step(dt: time)`
- `paint()`

- Chu kỳ (ms): mặc định 6800; 2400…12000.

## Cách ghép vào cảnh

Đặt canvas trước phần tử cần đọc. Canvas đục, không phải lớp phủ alpha.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4d-conservation-tray";
function init() { setup(cv.w, cv.h, 6800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Kiểm trên card

Mặc định 192 × 64; tỷ lệ theo canvas, không tải ảnh hoặc phông ngoài. Chuyển động theo thời gian đã kẹp. Giữ ngân sách mặc định 3.000 bước của cảnh thử.

Cảnh thử: `packages/TESTS/scenes/fx-s4d-conservation-tray.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
