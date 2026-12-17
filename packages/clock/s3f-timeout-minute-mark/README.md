# Vạch giây giờ nghỉ
`clock/s3f-timeout-minute-mark@0.1.0` · DOM Script 2.0

MM:SS trong giờ hiện tại, dấu trừ tăng dần mỗi 15 giây; không phải đếm ngược. Bộ định thời gọi mỗi giây. Không có giờ thật thì trả dấu gạch; trên devkit dùng giờ giả xác định.

## API
- `s3f_timeout_minute_mark_setup(e: el)`: phần tử text có `max="30"`.
- `s3f_timeout_minute_mark_tick()`: gọi bằng `every(1s, ...)`.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #242137"></div><div rect="9,6,3,7" style="background: #e1b6ff"></div><div rect="9,55,174,2" style="background: #e1b6ff"></div><div rect="16,4,164,13"><text style="color: #e1b6ff; font-family: pixel8; text-align: left">TIMEOUT LOG</text></div><div rect="10,25,172,26"><text id="value" max="30" style="color: #f3f7ff; font-family: pixel16; text-align: center">00:00:00</text></div>
</scene>
<script>
import { s3f_timeout_minute_mark_setup, s3f_timeout_minute_mark_tick } from "clock/s3f-timeout-minute-mark";
function pulse() { s3f_timeout_minute_mark_tick(); }
every(1s, pulse);
function init() { s3f_timeout_minute_mark_setup(#value); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/clock-s3f-timeout-minute-mark.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
