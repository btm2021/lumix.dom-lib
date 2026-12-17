# Nền mắt dệt tròn

`bg/s4c-woven-orbits@0.1.0`

Mắt vải tròn biểu diễn bằng các dây cung, lộ theo nhịp lệch thấp sáng giữa mẫu.

## API và thiết lập

`setup(w: int,h: int,p: int,period: int)` nhận kích thước thật của canvas từ 64×32 px, bộ màu và chu kỳ. `step(dt: time)` kẹp thời gian 0–100 ms. `paint()` chạy trong `draw()`. Canvas đục nên đặt trước nội dung. Ảnh minh họa xem trên cảnh K3 mặc định; các bộ màu đều tính tại bước dịch.

- `palette`: Bộ màu vật liệu, mặc định `2` (từ `0` đến `4`).
- `period`: Chu kỳ (ms), mặc định `10500` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s4c-woven-orbits";
function init() { setup(cv.w, cv.h, 2, 10500); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
<div rect="12,21,168,26"><text style="font-family: pixel16; text-align: center; color: #f3e8d4">VẢI MỘC</text></div>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/bg-s4c-woven-orbits.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
