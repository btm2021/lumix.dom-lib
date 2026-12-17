# Khúc cua về đích
`border/s3f-finish-chicane@0.1.0` · DOM Script 2.0

Một chuỗi khối gấp khúc ở bốn góc và dòng tín hiệu lần lượt về đích. Canvas đục: đặt trước; vùng giữa để trống để bên trên vẽ nội dung. Không xem canvas là lớp trong suốt.

## API
- `setup(w: int, h: int, period: time)`: 1.800–12.000 ms, mặc định 4.800 ms.
- `step(dt: time)`: đẩy thời gian.
- `paint()`: vẽ vào canvas.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="10,18,172,26"><text style="color: #eef3fe; font-family: pixel16; text-align: center">FINISH</text></div><div rect="10,43,172,13"><text style="color: #fff4b7; font-family: pixel8; text-align: center">MATCH 04</text></div>
<script for="cv">
import { setup, step, paint } from "border/s3f-finish-chicane";
function init() { setup(cv.w, cv.h, 4800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/border-s3f-finish-chicane.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
