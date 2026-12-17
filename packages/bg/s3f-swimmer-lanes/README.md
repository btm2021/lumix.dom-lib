# Làn bơi thi đấu
`bg/s3f-swimmer-lanes@0.1.0` · DOM Script 2.0

Dây phao chia tầng và vệt nước ngắn chạy ngược chiều cạnh hai vạch xuất phát. Canvas đục: đặt trước tiêu đề hoặc nội dung chính.

## API
- `setup(w: int, h: int, period: time)`: 1.800–12.000 ms, mặc định 4.800 ms.
- `step(dt: time)`: đẩy thời gian.
- `paint()`: vẽ vào canvas.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="16,25,160,16" style="background: #0a0e18"></div><div rect="20,27,110,13"><text style="color: #edf5ff; font-family: pixel8; text-align: left">SWIM</text></div><div rect="143,29,2,7" style="background: #65def5"></div><div rect="152,27,24,13"><text style="color: #65def5; font-family: pixel8; text-align: left">08</text></div>
<script for="cv">
import { setup, step, paint } from "bg/s3f-swimmer-lanes";
function init() { setup(cv.w, cv.h, 4800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/bg-s3f-swimmer-lanes.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
