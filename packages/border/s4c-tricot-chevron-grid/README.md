# Viền móc đan tricot

`border/s4c-tricot-chevron-grid@0.1.0`

Hàng móc chữ V đi đối hướng, vệt sáng trở lại độc lập từng cụm.

## API và thiết lập

`setup(w: int,h: int,p: int,period: int)` nhận kích thước thật của canvas từ 64×32 px, bộ màu và chu kỳ. `step(dt: time)` kẹp thời gian 0–100 ms. `paint()` chạy trong `draw()`. Canvas đục nên đặt trước nội dung. Chỉ vẽ nét màu trong dải 8 px trên bốn mép; vùng giữa không phát sáng.

- `palette`: Bộ màu vật liệu, mặc định `3` (từ `0` đến `4`).
- `period`: Chu kỳ (ms), mặc định `8350` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/s4c-tricot-chevron-grid";
function init() { setup(cv.w, cv.h, 3, 8350); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/border-s4c-tricot-chevron-grid.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
