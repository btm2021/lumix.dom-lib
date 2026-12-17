# Giờ ga đối chiếu UTC
`clock/s4f-platform-utc7@0.1.0` · DOM Script 2.0

Hiện giờ địa phương và UTC đối chiếu, mặc định múi giờ Việt Nam, số giây theo card. Bộ định thời gọi mỗi giây. Không có giờ thật thì trả dấu gạch; trên devkit dùng giờ giả xác định.

## API
- `s4f_platform_utc7_setup(e: el)`: phần tử text có `max="30"`.
- `s4f_platform_utc7_tick()`: gọi bằng `every(1s, ...)`.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #142a35"></div><div rect="9,6,3,7" style="background: #8aeafa"></div><div rect="9,55,174,2" style="background: #8aeafa"></div><div rect="16,4,164,13"><text style="color: #8aeafa; font-family: pixel8; text-align: left">VN / UTC</text></div><div rect="8,26,176,15"><text id="value" max="30" style="color: #f3f7ff; font-family: pixel8; text-align: center">00:00:00</text></div>
</scene>
<script>
import { s4f_platform_utc7_setup, s4f_platform_utc7_tick } from "clock/s4f-platform-utc7";
function pulse() { s4f_platform_utc7_tick(); }
every(1s, pulse);
function init() { s4f_platform_utc7_setup(#value); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/clock-s4f-platform-utc7.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
