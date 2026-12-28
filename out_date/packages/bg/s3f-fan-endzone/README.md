# Khán giả hai đầu sân
`bg/s3f-fan-endzone@0.1.0` · DOM Script 2.0

Chữ nổi trên những chùm thanh mô phỏng khán giả đang giơ cờ đồng loạt. Canvas đục: đặt trước tiêu đề hoặc nội dung chính.

## API
- `setup(w: int, h: int, period: time)`: 1.800–12.000 ms, mặc định 4.800 ms.
- `step(dt: time)`: đẩy thời gian.
- `paint()`: vẽ vào canvas.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="16,25,160,16" style="background: #0a0e18"></div><div rect="20,27,110,13"><text style="color: #edf5ff; font-family: pixel8; text-align: left">FANS</text></div><div rect="143,29,2,7" style="background: #ff91bb"></div><div rect="152,27,24,13"><text style="color: #ff91bb; font-family: pixel8; text-align: left">10</text></div>
<script for="cv">
import { setup, step, paint } from "bg/s3f-fan-endzone";
function init() { setup(cv.w, cv.h, 4800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/bg-s3f-fan-endzone.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
