# fx/s4d-end-credit-strip 0.1.0

Dải vạch credit đi lên với ba độ dài luân phiên, dừng nhẹ ở cuối. Không giả chữ chạy hoặc kéo cắt glyph.

## API

- `setup(w: int, h: int, period: time)`
- `step(dt: time)`
- `paint()`

- Chu kỳ (ms): mặc định 7400; 2400…12000.

## Cách ghép vào cảnh

Đặt canvas trước phần tử cần đọc. Canvas đục, không phải lớp phủ alpha.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4d-end-credit-strip";
function init() { setup(cv.w, cv.h, 7400ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Kiểm trên card

Mặc định 192 × 64; tỷ lệ theo canvas, không tải ảnh hoặc phông ngoài. Chuyển động theo thời gian đã kẹp. Giữ ngân sách mặc định 3.000 bước của cảnh thử.

Cảnh thử: `packages/TESTS/scenes/fx-s4d-end-credit-strip.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
