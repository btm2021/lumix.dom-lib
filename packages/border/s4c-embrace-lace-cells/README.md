# Viền ren mắt ôm

`border/s4c-embrace-lace-cells@0.1.0`

Ren dệt ôm theo giao chéo, mỗi mắt rút nhẹ về đường căn hai mép.

## API và thiết lập

`setup(w: int,h: int,p: int,period: int)` nhận kích thước thật của canvas từ 64×32 px, bộ màu và chu kỳ. `step(dt: time)` kẹp thời gian 0–100 ms. `paint()` chạy trong `draw()`. Canvas đục nên đặt trước nội dung. Chỉ vẽ nét màu trong dải 8 px trên bốn mép; vùng giữa không phát sáng.

- `palette`: Bộ màu vật liệu, mặc định `2` (từ `0` đến `4`).
- `period`: Chu kỳ (ms), mặc định `10300` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/s4c-embrace-lace-cells";
function init() { setup(cv.w, cv.h, 2, 10300); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/border-s4c-embrace-lace-cells.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
