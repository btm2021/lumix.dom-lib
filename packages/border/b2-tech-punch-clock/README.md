# Đồng hồ dập công

`border/b2-tech-punch-clock@0.1.0`

Xen kẽ thẻ dập có ô đậm/nhạt; đầu dập thụt lên xuống ở từng ô rồi sang ô kế, phù hợp màn đếm công việc.

## Cách dùng

- `setup(w: int, h: int, palette: int, period: int)`: đặt kích thước, bộ màu và chu kỳ.
- `step(dt: time)`: cộng thời gian khung, kẹp mỗi lần cập nhật trong 0–100 ms.
- `paint()`: vẽ viền trong `draw()` của canvas.

`palette` có bốn bộ màu theo thứ tự: antenna-blue, amber-signal, green-phosphor, night-violet. Mặc định `1` (amber-signal).
`period` từ 2.800 đến 12.000 ms; mặc định 8.800 ms.

Canvas đục: đặt nó trước nội dung. Bắt đầu từ 64×32 px, chừa 8 px mỗi cạnh; nội dung có thể đặt từ tọa độ (8, 8) trở vào.

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/b2-tech-punch-clock";
function init() { setup(cv.w, cv.h, 1, 8800); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh thử: `packages/TESTS/scenes/border-b2-tech-punch-clock.dom`.
