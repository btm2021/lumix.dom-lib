# Hành trình xi lanh
`fx/s4f-cylinder-stroke@0.1.0` · DOM Script 2.0

Một đầu piston thay đổi độ dài qua chu kỳ, thân máy cố định. Canvas đục: chỉ dùng trên vùng hiệu ứng riêng, không đặt lên nội dung cần giữ.

## API
- `setup(w: int, h: int, period: time)`: 1.800–12.000 ms, mặc định 4.800 ms.
- `step(dt: time)`: đẩy thời gian.
- `paint()`: vẽ vào canvas.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,45"><canvas id="cv"></canvas></div><div rect="0,45,192,19" style="background: #282137"></div><div rect="7,49,2,9" style="background: #dcb7ff"></div>
<div rect="14,48,125,13"><text style="color: #f5f7fc; font-family: pixel8; text-align: left">STROKE</text></div><div rect="142,48,42,13"><text style="color: #dcb7ff; font-family: pixel8; text-align: left">AUTO</text></div>
<script for="cv">
import { setup, step, paint } from "fx/s4f-cylinder-stroke";
function init() { setup(cv.w, cv.h, 4800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/fx-s4f-cylinder-stroke.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
