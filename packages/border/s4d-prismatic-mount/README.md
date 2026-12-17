# border/s4d-prismatic-mount 0.1.0

Ngàm lăng kính tụ ánh sáng tại bốn góc theo nhịp lệch. Chừa tâm cho chữ và dải ảnh trên mặt canvas.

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
import { setup, step, paint } from "border/s4d-prismatic-mount";
function init() { setup(cv.w, cv.h, 8500ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Kiểm trên card

Mặc định 192 × 64; tỷ lệ theo canvas, không tải ảnh hoặc phông ngoài. Chuyển động theo thời gian đã kẹp. Giữ ngân sách mặc định 3.000 bước của cảnh thử.

Cảnh thử: `packages/TESTS/scenes/border-s4d-prismatic-mount.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
