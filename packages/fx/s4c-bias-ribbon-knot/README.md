# Hiệu ứng nút dải xéo

`fx/s4c-bias-ribbon-knot@0.1.0`

Dải xéo đan nhau theo hai nửa bảng, lớp sáng chỉ lộ trong một đoạn nhỏ.

## API và thiết lập

`setup(w: int,h: int,p: int,period: int)` nhận kích thước thật của canvas từ 64×32 px, bộ màu và chu kỳ. `step(dt: time)` kẹp thời gian 0–100 ms. `paint()` chạy trong `draw()`. Canvas đục nên đặt trước nội dung. Ảnh minh họa xem trên cảnh K3 mặc định; các bộ màu đều tính tại bước dịch.

- `palette`: Bộ màu vật liệu, mặc định `2` (từ `0` đến `4`).
- `period`: Chu kỳ (ms), mặc định `9800` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4c-bias-ribbon-knot";
function init() { setup(cv.w, cv.h, 2, 9800); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/fx-s4c-bias-ribbon-knot.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
