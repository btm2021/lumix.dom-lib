# Cung kim tay

`fx/s4c-needle-arch@0.1.0`

Hai kim tay đi theo cung bậc thang, dấu đầu kim nhỏ và không chớp toàn bảng.

## API và thiết lập

`setup(w: int,h: int,p: int,period: int)` nhận kích thước thật của canvas từ 64×32 px, bộ màu và chu kỳ. `step(dt: time)` kẹp thời gian 0–100 ms. `paint()` chạy trong `draw()`. Canvas đục nên đặt trước nội dung. Ảnh minh họa xem trên cảnh K3 mặc định; các bộ màu đều tính tại bước dịch.

- `palette`: Bộ màu vật liệu, mặc định `2` (từ `0` đến `4`).
- `period`: Chu kỳ (ms), mặc định `8200` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4c-needle-arch";
function init() { setup(cv.w, cv.h, 2, 8200); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/fx-s4c-needle-arch.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
