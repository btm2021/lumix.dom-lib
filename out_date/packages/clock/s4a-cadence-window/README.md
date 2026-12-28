# GIỜ CHU KỲ · clock/s4a-cadence-window

Khung phụ hiển thị phút trong chu kỳ 17 phút bắt đầu từ 00 giờ; chấm vẫn chạy theo giây thật trong mỗi phút.

## API

`s4a_cadence_window_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_cadence_window_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #19100a"></div>
<div rect="6,4,180,56" style="background: #392c1f"></div>
<div rect="13,9,6,3" style="background: #a1873c"></div>
<div rect="23,9,6,3" style="background: #a1873c"></div>
<div rect="33,9,6,3" style="background: #a1873c"></div>
<div rect="43,9,6,3" style="background: #a1873c"></div>
<div rect="53,9,6,3" style="background: #a1873c"></div>
<div rect="63,9,6,3" style="background: #a1873c"></div>
<div rect="73,9,6,3" style="background: #a1873c"></div>
<div rect="83,9,6,3" style="background: #a1873c"></div>
<div rect="93,9,6,3" style="background: #a1873c"></div>
<div rect="103,9,6,3" style="background: #a1873c"></div>
<div rect="113,9,6,3" style="background: #a1873c"></div>
<div rect="123,9,6,3" style="background: #a1873c"></div>
<div rect="133,9,6,3" style="background: #a1873c"></div>
<div rect="143,9,6,3" style="background: #a1873c"></div>
<div rect="153,9,6,3" style="background: #a1873c"></div>
<div rect="163,9,6,3" style="background: #a1873c"></div>
<div rect="173,9,6,3" style="background: #a1873c"></div>
<div rect="12,51,168,2" style="background: #a1873c"></div>
<div id="a_pin" rect="15,7,4,5" style="background: #fff0bc"></div>
<div id="b_pin" rect="16,49,4,5" style="background: #f5c85f"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #fff0bc">GIỜ CHU KỲ</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #fff0bc">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #f5c85f">------------------</text></div>
</scene>
<script>
import { s4a_cadence_window_setup, s4a_cadence_window_tick } from "clock/s4a-cadence-window";
function init() { s4a_cadence_window_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_cadence_window_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-cadence-window.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
