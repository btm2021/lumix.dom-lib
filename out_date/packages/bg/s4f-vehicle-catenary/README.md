# Dây điện trên cao
`bg/s4f-vehicle-catenary@0.1.0` · DOM Script 2.0

Cột điện căng dây bậc và chấm bảo trì chạy bên cạnh, chừa giữa cho dòng điểm đến. Canvas đục: đặt trước tiêu đề hoặc nội dung chính.

## API
- `setup(w: int, h: int, period: time)`: 1.800–12.000 ms, mặc định 4.800 ms.
- `step(dt: time)`: đẩy thời gian.
- `paint()`: vẽ vào canvas.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="16,25,160,16" style="background: #0a0e18"></div><div rect="20,27,110,13"><text style="color: #dff6ff; font-family: pixel8; text-align: left">POWER</text></div><div rect="143,29,2,7" style="background: #ffc684"></div><div rect="152,27,24,13"><text style="color: #ffc684; font-family: pixel8; text-align: left">05</text></div>
<script for="cv">
import { setup, step, paint } from "bg/s4f-vehicle-catenary";
function init() { setup(cv.w, cv.h, 4800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/bg-s4f-vehicle-catenary.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
