# Giờ ca thi đấu bơi
`clock/s3f-pool-session-clock@0.1.0` · DOM Script 2.0

Hiện giờ chữ H và phút chữ M, hiển thị giây mặc định. Bộ định thời gọi mỗi giây. Không có giờ thật thì trả dấu gạch; trên devkit dùng giờ giả xác định.

## API
- `s3f_pool_session_clock_setup(e: el)`: phần tử text có `max="30"`.
- `s3f_pool_session_clock_tick()`: gọi bằng `every(1s, ...)`.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #182841"></div><div rect="9,6,3,7" style="background: #79dbff"></div><div rect="9,55,174,2" style="background: #79dbff"></div><div rect="16,4,164,13"><text style="color: #79dbff; font-family: pixel8; text-align: left">POOL SESSION</text></div><div rect="10,25,172,26"><text id="value" max="30" style="color: #f3f7ff; font-family: pixel16; text-align: center">00:00:00</text></div>
</scene>
<script>
import { s3f_pool_session_clock_setup, s3f_pool_session_clock_tick } from "clock/s3f-pool-session-clock";
function pulse() { s3f_pool_session_clock_tick(); }
every(1s, pulse);
function init() { s3f_pool_session_clock_setup(#value); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/clock-s3f-pool-session-clock.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
