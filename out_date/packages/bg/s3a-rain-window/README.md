# bg/s3a-rain-window 0.1.0

Từng giọt đi dọc kính tàu, bên ngoài còn hai lớp phản xạ chéo. Vẽ dưới chữ để giữ độ tương phản.

## API

- `setup(w: int, h: int, palettev: int, period: time)`: tông Metro (0), Amber (1), Ultraviolet (2); chu kỳ mặc định 7500 ms.
- `step(dt: time)` và `paint()`: chạy trong `update` và `draw` tương ứng.

Canvas đục: đặt bên dưới các phần tử chữ, nút và ảnh.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>

<div rect="4,17,184,26"><text style="font-family: pixel16; text-align: center; color: #defaff">MƯA QUA KÍNH</text></div>
<script for="cv">
import { setup, step, paint } from "bg/s3a-rain-window";
function init() { setup(cv.w, cv.h, 0, 7500ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/bg-s3a-rain-window.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
