# fx/s4b-safe-channel-arc 0.1.0

Lối đi luồn giữa hai hàng tiêu báo. Nét dẫn sóng sáng theo từng khúc cong, không dùng để dẫn hướng ngoài thực tế.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 12100 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s4b-safe-channel-arc";
function init() { setup(cv.w, cv.h, 12100); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s4b-safe-channel-arc.dom`. Không cần mạng hay tài nguyên ngoài gói.
