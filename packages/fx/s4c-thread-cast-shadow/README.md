# Bóng sợi chạy

`fx/s4c-thread-cast-shadow@0.1.0`

Sợi sáng đi ngang, bóng dài hơn ở một nửa như mẫu dùng đèn một phía.

## API và thiết lập

`setup(w: int,h: int,p: int,period: int)` nhận kích thước thật của canvas từ 64×32 px, bộ màu và chu kỳ. `step(dt: time)` kẹp thời gian 0–100 ms. `paint()` chạy trong `draw()`. Canvas đục nên đặt trước nội dung. Ảnh minh họa xem trên cảnh K3 mặc định; các bộ màu đều tính tại bước dịch.

- `palette`: Bộ màu vật liệu, mặc định `0` (từ `0` đến `4`).
- `period`: Chu kỳ (ms), mặc định `10800` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/s4c-thread-cast-shadow";
function init() { setup(cv.w, cv.h, 0, 10800); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/fx-s4c-thread-cast-shadow.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
