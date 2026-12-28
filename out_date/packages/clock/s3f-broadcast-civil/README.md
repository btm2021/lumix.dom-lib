# Giờ phát sóng
`clock/s3f-broadcast-civil@0.1.0` · DOM Script 2.0

Gắn nhãn LT cho giờ địa phương, đổi dấu phân cách mềm theo giây. Bộ định thời gọi mỗi giây. Không có giờ thật thì trả dấu gạch; trên devkit dùng giờ giả xác định.

## API
- `s3f_broadcast_civil_setup(e: el)`: phần tử text có `max="30"`.
- `s3f_broadcast_civil_tick()`: gọi bằng `every(1s, ...)`.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #142c2c"></div><div rect="9,6,3,7" style="background: #92ffe8"></div><div rect="9,55,174,2" style="background: #92ffe8"></div><div rect="16,4,164,13"><text style="color: #92ffe8; font-family: pixel8; text-align: left">LOCAL FEED</text></div><div rect="10,25,172,26"><text id="value" max="30" style="color: #f3f7ff; font-family: pixel16; text-align: center">00:00:00</text></div>
</scene>
<script>
import { s3f_broadcast_civil_setup, s3f_broadcast_civil_tick } from "clock/s3f-broadcast-civil";
function pulse() { s3f_broadcast_civil_tick(); }
every(1s, pulse);
function init() { s3f_broadcast_civil_setup(#value); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/clock-s3f-broadcast-civil.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
