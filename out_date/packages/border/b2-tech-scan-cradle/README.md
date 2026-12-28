# Rãnh khóa đầu quét

`border/b2-tech-scan-cradle@0.1.0`

Hai rãnh xanh giữ đầu quét trong đường ray, dấu bám vàng chạy đuổi sau. Cụm chia ô nên không cần quét hết chiều dài bảng.

## Cách dùng

- `setup(w: int, h: int, palette: int, period: int)`: đặt kích thước, bộ màu và chu kỳ.
- `step(dt: time)`: cộng thời gian khung, kẹp mỗi lần cập nhật trong 0–100 ms.
- `paint()`: vẽ viền trong `draw()` của canvas.

`palette` có bốn bộ màu theo thứ tự: antenna-blue, amber-signal, green-phosphor, night-violet. Mặc định `0` (antenna-blue).
`period` từ 2.800 đến 12.000 ms; mặc định 4.700 ms.

Canvas đục: đặt nó trước nội dung. Bắt đầu từ 64×32 px, chừa 8 px mỗi cạnh; nội dung có thể đặt từ tọa độ (8, 8) trở vào.

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-tech-scan-cradle";
function init() { setup(cv.w, cv.h, 0, 4700); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-tech-scan-cradle.dom`.
