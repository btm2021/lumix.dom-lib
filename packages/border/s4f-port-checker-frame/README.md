# Viền ô kiểm cổng
`border/s4f-port-checker-frame@0.1.0` · DOM Script 2.0

Ô kiểm cổng vuông chạy quanh phần mép, tâm dùng cho số liệu bảng máy. Canvas đục: đặt trước; vùng giữa để trống để bên trên vẽ nội dung. Không xem canvas là lớp trong suốt.

## API
- `setup(w: int, h: int, period: time)`: 1.800–12.000 ms, mặc định 4.800 ms.
- `step(dt: time)`: đẩy thời gian.
- `paint()`: vẽ vào canvas.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="10,18,172,26"><text style="color: #eef3fe; font-family: pixel16; text-align: center">PORT</text></div><div rect="10,43,172,13"><text style="color: #fff1b2; font-family: pixel8; text-align: center">NODE 09</text></div>
<script for="cv">
import { setup, step, paint } from "border/s4f-port-checker-frame";
function init() { setup(cv.w, cv.h, 4800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/border-s4f-port-checker-frame.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
