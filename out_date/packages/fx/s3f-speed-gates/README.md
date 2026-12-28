# Đo làn tốc độ
`fx/s3f-speed-gates@0.1.0` · DOM Script 2.0

Năm cổng đo trải chiều sâu; mỗi cổng sáng trong lượt riêng, không nháy cả tấm. Canvas đục: chỉ dùng trên vùng hiệu ứng riêng, không đặt lên nội dung cần giữ.

## API
- `setup(w: int, h: int, period: time)`: 1.800–12.000 ms, mặc định 4.800 ms.
- `step(dt: time)`: đẩy thời gian.
- `paint()`: vẽ vào canvas.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,45"><canvas id="cv"></canvas></div><div rect="0,45,192,19" style="background: #142633"></div><div rect="7,49,2,9" style="background: #7feafd"></div>
<div rect="14,48,125,13"><text style="color: #f5f7fc; font-family: pixel8; text-align: left">TIMING</text></div><div rect="142,48,42,13"><text style="color: #7feafd; font-family: pixel8; text-align: left">LIVE</text></div>
<script for="cv">
import { setup, step, paint } from "fx/s3f-speed-gates";
function init() { setup(cv.w, cv.h, 4800ms); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
</scene>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/fx-s3f-speed-gates.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
