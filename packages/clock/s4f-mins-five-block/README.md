# Khối năm phút
`clock/s4f-mins-five-block@0.1.0` · DOM Script 2.0

Số thứ tự khối 5 phút kể từ nửa đêm và giây từ đầu khối. Bộ định thời gọi mỗi giây. Không có giờ thật thì trả dấu gạch; trên devkit dùng giờ giả xác định.

## API
- `s4f_mins_five_block_setup(e: el)`: phần tử text có `max="30"`.
- `s4f_mins_five_block_tick()`: gọi bằng `every(1s, ...)`.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #2a2332"></div><div rect="9,6,3,7" style="background: #d7b6ff"></div><div rect="9,55,174,2" style="background: #d7b6ff"></div><div rect="16,4,164,13"><text style="color: #d7b6ff; font-family: pixel8; text-align: left">5 MIN BLOCK</text></div><div rect="10,25,172,26"><text id="value" max="30" style="color: #f3f7ff; font-family: pixel16; text-align: center">00:00:00</text></div>
</scene>
<script>
import { s4f_mins_five_block_setup, s4f_mins_five_block_tick } from "clock/s4f-mins-five-block";
function pulse() { s4f_mins_five_block_tick(); }
every(1s, pulse);
function init() { s4f_mins_five_block_setup(#value); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/clock-s4f-mins-five-block.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.
