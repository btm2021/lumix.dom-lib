# THƯỚC GIỜ · clock/s4a-minute-traverse

Con trỏ trên đi theo phút, bên dưới chạy theo giây. Có thể theo dõi cả hai mà vẫn đọc HH:MM:SS.

## API

`s4a_minute_traverse_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_minute_traverse_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #081226"></div>
<div rect="6,4,180,56" style="background: #20395a"></div>
<div rect="14,9,162,1" style="background: #426989"></div>
<div rect="14,52,162,1" style="background: #426989"></div>
<div rect="15,7,2,4" style="background: #426989"></div>
<div rect="35,7,2,4" style="background: #426989"></div>
<div rect="55,7,2,4" style="background: #426989"></div>
<div rect="75,7,2,4" style="background: #426989"></div>
<div rect="95,7,2,4" style="background: #426989"></div>
<div rect="115,7,2,4" style="background: #426989"></div>
<div rect="135,7,2,4" style="background: #426989"></div>
<div rect="155,7,2,4" style="background: #426989"></div>
<div rect="175,7,2,4" style="background: #426989"></div>
<div id="a_pin" rect="16,7,4,4" style="background: #dbf3ff"></div>
<div id="b_pin" rect="173,51,4,4" style="background: #74c6fb"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #dbf3ff">THƯỚC GIỜ</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #dbf3ff">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #74c6fb">------------------</text></div>
</scene>
<script>
import { s4a_minute_traverse_setup, s4a_minute_traverse_tick } from "clock/s4a-minute-traverse";
function init() { s4a_minute_traverse_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_minute_traverse_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-minute-traverse.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
