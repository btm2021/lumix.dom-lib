# BƯỚC CHUYỂN · clock/s4a-turn-indicator

Bước đếm từ đầu phút, mỗi 6 giây. Chấm nhỏ thứ hai giảm sáng giữa bước, không làm chớp đồng hồ.

## API

`s4a_turn_indicator_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_turn_indicator_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #19100a"></div>
<div rect="6,4,180,56" style="background: #392c1f"></div>
<div rect="15,9,8,2" style="background: #a1873c"></div>
<div rect="32,9,8,2" style="background: #a1873c"></div>
<div rect="49,9,8,2" style="background: #a1873c"></div>
<div rect="66,9,8,2" style="background: #a1873c"></div>
<div rect="83,9,8,2" style="background: #a1873c"></div>
<div rect="100,9,8,2" style="background: #a1873c"></div>
<div rect="117,9,8,2" style="background: #a1873c"></div>
<div rect="134,9,8,2" style="background: #a1873c"></div>
<div rect="151,9,8,2" style="background: #a1873c"></div>
<div rect="168,9,8,2" style="background: #a1873c"></div>
<div rect="16,52,8,2" style="background: #a1873c"></div>
<div rect="33,52,8,2" style="background: #a1873c"></div>
<div rect="50,52,8,2" style="background: #a1873c"></div>
<div rect="67,52,8,2" style="background: #a1873c"></div>
<div rect="84,52,8,2" style="background: #a1873c"></div>
<div rect="101,52,8,2" style="background: #a1873c"></div>
<div rect="118,52,8,2" style="background: #a1873c"></div>
<div rect="135,52,8,2" style="background: #a1873c"></div>
<div rect="152,52,8,2" style="background: #a1873c"></div>
<div rect="169,52,8,2" style="background: #a1873c"></div>
<div id="a_pin" rect="18,7,4,4" style="background: #fff0bc"></div>
<div id="b_pin" rect="18,50,4,4" style="background: #f5c85f"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #fff0bc">BƯỚC CHUYỂN</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #fff0bc">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #f5c85f">------------------</text></div>
</scene>
<script>
import { s4a_turn_indicator_setup, s4a_turn_indicator_tick } from "clock/s4a-turn-indicator";
function init() { s4a_turn_indicator_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_turn_indicator_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-turn-indicator.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
