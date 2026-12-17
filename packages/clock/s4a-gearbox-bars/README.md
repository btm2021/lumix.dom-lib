# GIỜ HỘP SỐ · clock/s4a-gearbox-bars

Từng đoạn 15 giây tương ứng một nấc minh họa của hộp số. Giờ đầy đủ vẫn hiện xuyên qua mọi nấc.

## API

`s4a_gearbox_bars_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_gearbox_bars_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #0a0d23"></div>
<div rect="6,4,180,56" style="background: #302750"></div>
<div rect="12,9,33,3" style="background: #664e98"></div>
<div rect="57,9,33,3" style="background: #664e98"></div>
<div rect="102,9,33,3" style="background: #664e98"></div>
<div rect="147,9,33,3" style="background: #664e98"></div>
<div rect="10,53,33,2" style="background: #664e98"></div>
<div rect="55,53,33,2" style="background: #664e98"></div>
<div rect="100,53,33,2" style="background: #664e98"></div>
<div rect="145,53,33,2" style="background: #664e98"></div>
<div id="a_pin" rect="14,7,4,4" style="background: #f3dcff"></div>
<div id="b_pin" rect="14,51,4,4" style="background: #b18cf2"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #f3dcff">GIỜ HỘP SỐ</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #f3dcff">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #b18cf2">------------------</text></div>
</scene>
<script>
import { s4a_gearbox_bars_setup, s4a_gearbox_bars_tick } from "clock/s4a-gearbox-bars";
function init() { s4a_gearbox_bars_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_gearbox_bars_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-gearbox-bars.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
