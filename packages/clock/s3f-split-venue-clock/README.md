# Giờ hai sân thi đấu
`clock/s3f-split-venue-clock@0.1.0` · DOM Script 2.0

Giờ sân chính và sân đối tác lệch mặc định hai tiếng; so sánh chuyển phút. Bộ định thời gọi mỗi giây. Không có giờ thật thì trả dấu gạch; trên devkit dùng giờ giả xác định.

## API
- `s3f_split_venue_clock_setup(e: el)`: phần tử text có `max="30"`.
- `s3f_split_venue_clock_tick()`: gọi bằng `every(1s, ...)`.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #122e24"></div><div rect="9,6,3,7" style="background: #80efb0"></div><div rect="9,55,174,2" style="background: #80efb0"></div><div rect="16,4,164,13"><text style="color: #80efb0; font-family: pixel8; text-align: left">VENUE A + B</text></div><div rect="8,26,176,15"><text id="value" max="30" style="color: #f3f7ff; font-family: pixel8; text-align: center">00:00:00</text></div>
</scene>
<script>
import { s3f_split_venue_clock_setup, s3f_split_venue_clock_tick } from "clock/s3f-split-venue-clock";
function pulse() { s3f_split_venue_clock_tick(); }
every(1s, pulse);
function init() { s3f_split_venue_clock_setup(#value); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/clock-s3f-split-venue-clock.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
