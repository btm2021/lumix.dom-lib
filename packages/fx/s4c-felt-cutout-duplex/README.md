# Hiệu ứng miếng nỉ cắt

`fx/s4c-felt-cutout-duplex@0.1.0`

Hai tấm nỉ phồng và co theo nhịp riêng, giữ một khe tối giữa mẫu.

## API và thiết lập

`setup(w: int,h: int,p: int,period: int)` nhận kích thước thật của canvas từ 64×32 px, bộ màu và chu kỳ. `step(dt: time)` kẹp thời gian 0–100 ms. `paint()` chạy trong `draw()`. Canvas đục nên đặt trước nội dung. Ảnh minh họa xem trên cảnh K3 mặc định; các bộ màu đều tính tại bước dịch.

- `palette`: Bộ màu vật liệu, mặc định `3` (từ `0` đến `4`).
- `period`: Chu kỳ (ms), mặc định `10600` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4c-felt-cutout-duplex";
function init() { setup(cv.w, cv.h, 3, 10600); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/fx-s4c-felt-cutout-duplex.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
