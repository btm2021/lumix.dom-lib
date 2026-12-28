# Nền mây nổi chìm

`bg/s4c-cane-over-under@0.1.0`

Vân mây ô bàn đan nổi chìm, ngắt nhịp từng mắt để không lấn chữ.

## API và thiết lập

`setup(w: int,h: int,p: int,period: int)` nhận kích thước thật của canvas từ 64×32 px, bộ màu và chu kỳ. `step(dt: time)` kẹp thời gian 0–100 ms. `paint()` chạy trong `draw()`. Canvas đục nên đặt trước nội dung. Ảnh minh họa xem trên cảnh K3 mặc định; các bộ màu đều tính tại bước dịch.

- `palette`: Bộ màu vật liệu, mặc định `3` (từ `0` đến `4`).
- `period`: Chu kỳ (ms), mặc định `11800` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/s4c-cane-over-under";
function init() { setup(cv.w, cv.h, 3, 11800); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
<div rect="12,21,168,26"><text style="font-family: pixel16; text-align: center; color: #f3e8d4">VẢI MỘC</text></div>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/bg-s4c-cane-over-under.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
