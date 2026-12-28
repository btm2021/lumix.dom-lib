# bg/s4d-duotone-matting 0.1.0

Hai mảng passe-partout cắt chéo nhau, độ chênh màu nhỏ để giữ khoảng thở cho tên triển lãm.

## API

- `setup(w: int, h: int, period: time)`
- `step(dt: time)`
- `paint()`

- Chu kỳ (ms): mặc định 10400; 2400…12000.

## Cách ghép vào cảnh

Đặt canvas trước phần tử cần đọc. Canvas đục, không phải lớp phủ alpha.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s4d-duotone-matting";
function init() { setup(cv.w, cv.h, 10400ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Kiểm trên card

Mặc định 192 × 64; tỷ lệ theo canvas, không tải ảnh hoặc phông ngoài. Chuyển động theo thời gian đã kẹp. Giữ ngân sách mặc định 3.000 bước của cảnh thử.

Cảnh thử: `packages/TESTS/scenes/bg-s4d-duotone-matting.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
