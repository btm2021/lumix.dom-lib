# Viền chỉ gáy

`border/s3c-spine-thread@0.1.0`

Mũi chỉ ngắn chạy lệch hàng trên và dưới, hai cạnh đứng giữ gáy tĩnh.

## API và thiết lập

- `setup(w: int,h: int,p: int,ms: int)` cài kích thước, bộ màu và chu kỳ; tối thiểu 64×32.
- `step(dt: time)` nhận thời gian khung, kẹp 0–100 ms.
- `paint()` vẽ trong `draw()` của canvas.
- Canvas đục, đặt trước phần tử chữ. Viền giới hạn dải 8 px, vùng giữa không xuất điểm sáng.

- `palette`: Bộ màu, mặc định `3` (từ `0` đến `3`).
- `period`: Chu kỳ (ms), mặc định `8600` (từ `4000` đến `15000`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/s3c-spine-thread";
function init() { setup(cv.w, cv.h, 3, 8600); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/border-s3c-spine-thread.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
