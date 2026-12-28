# Nền tà vẹt đêm
`bg/s4f-midnight-rail-bed@0.1.0` · DOM Script 2.0

Đường ray dài, tà vẹt xếp lệch và dấu tàu dịch dọc một trong hai làn. Canvas đục: đặt trước tiêu đề hoặc nội dung chính.

## API
- `setup(w: int, h: int, period: time)`: 1.800–12.000 ms, mặc định 4.800 ms.
- `step(dt: time)`: đẩy thời gian.
- `paint()`: vẽ vào canvas.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="16,25,160,16" style="background: #0a0e18"></div><div rect="20,27,110,13"><text style="color: #dff6ff; font-family: pixel8; text-align: left">RAIL</text></div><div rect="143,29,2,7" style="background: #d3d5f3"></div><div rect="152,27,24,13"><text style="color: #d3d5f3; font-family: pixel8; text-align: left">15</text></div>
<script for="cv">
import { setup, step, paint } from "bg/s4f-midnight-rail-bed";
function init() { setup(cv.w, cv.h, 4800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/bg-s4f-midnight-rail-bed.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
