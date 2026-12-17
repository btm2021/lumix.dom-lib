# border/s3a-night-kiosk 0.1.0

Hai dải hạt nhỏ ôm mép, gần góc là nẹp treo và điểm sáng xuất hiện xen nhịp như biển quầy đêm.

## API

- `setup(w: int, h: int, palettev: int, period: time)`: tông Metro (0), Amber (1), Ultraviolet (2); chu kỳ mặc định 9200 ms.
- `step(dt: time)` và `paint()`: chạy trong `update` và `draw` tương ứng.

Canvas đục: đặt bên dưới các phần tử chữ, nút và ảnh.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>

<div rect="4,17,184,26"><text style="font-family: pixel16; text-align: center; color: #defaff">BẾN TRUNG TÂM</text></div>
<div rect="4,41,184,13"><text style="font-family: pixel8; text-align: center; color: #75bcb9">ĐÈN TÍN HIỆU  ·  08</text></div>
<script for="cv">
import { setup, step, paint } from "border/s3a-night-kiosk";
function init() { setup(cv.w, cv.h, 0, 9200ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/border-s3a-night-kiosk.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
