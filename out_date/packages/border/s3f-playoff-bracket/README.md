# Viền nhánh vòng loại
`border/s3f-playoff-bracket@0.1.0` · DOM Script 2.0

Dấu hình ngoặc lặp tại bốn mép, tín hiệu chạy theo từng cặp đấu. Canvas đục: đặt trước; vùng giữa để trống để bên trên vẽ nội dung. Không xem canvas là lớp trong suốt.

## API
- `setup(w: int, h: int, period: time)`: 1.800–12.000 ms, mặc định 4.800 ms.
- `step(dt: time)`: đẩy thời gian.
- `paint()`: vẽ vào canvas.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<div rect="10,18,172,26"><text style="color: #eef3fe; font-family: pixel16; text-align: center">PLAYOFF</text></div><div rect="10,43,172,13"><text style="color: #f4b7e7; font-family: pixel8; text-align: center">MATCH 10</text></div>
<script for="cv">
import { setup, step, paint } from "border/s3f-playoff-bracket";
function init() { setup(cv.w, cv.h, 4800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/border-s3f-playoff-bracket.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
