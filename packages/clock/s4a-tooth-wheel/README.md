# BÁNH RĂNG GIỜ · clock/s4a-tooth-wheel

Cặp chốt trên hàng răng lăn theo số giây card; số đánh dấu khớp với giây hiển thị.

## API

`s4a_tooth_wheel_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_tooth_wheel_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #19100a"></div>
<div rect="6,4,180,56" style="background: #392c1f"></div>
<div rect="14,8,7,2" style="background: #a1873c"></div>
<div rect="28,8,7,2" style="background: #a1873c"></div>
<div rect="42,8,7,2" style="background: #a1873c"></div>
<div rect="56,8,7,2" style="background: #a1873c"></div>
<div rect="70,8,7,2" style="background: #a1873c"></div>
<div rect="84,8,7,2" style="background: #a1873c"></div>
<div rect="98,8,7,2" style="background: #a1873c"></div>
<div rect="112,8,7,2" style="background: #a1873c"></div>
<div rect="126,8,7,2" style="background: #a1873c"></div>
<div rect="140,8,7,2" style="background: #a1873c"></div>
<div rect="154,8,7,2" style="background: #a1873c"></div>
<div rect="168,8,7,2" style="background: #a1873c"></div>
<div rect="15,52,11,2" style="background: #a1873c"></div>
<div rect="29,52,11,2" style="background: #a1873c"></div>
<div rect="43,52,11,2" style="background: #a1873c"></div>
<div rect="57,52,11,2" style="background: #a1873c"></div>
<div rect="71,52,11,2" style="background: #a1873c"></div>
<div rect="85,52,11,2" style="background: #a1873c"></div>
<div rect="99,52,11,2" style="background: #a1873c"></div>
<div rect="113,52,11,2" style="background: #a1873c"></div>
<div rect="127,52,11,2" style="background: #a1873c"></div>
<div rect="141,52,11,2" style="background: #a1873c"></div>
<div rect="155,52,11,2" style="background: #a1873c"></div>
<div rect="169,52,11,2" style="background: #a1873c"></div>
<div id="a_pin" rect="18,6,5,4" style="background: #fff0bc"></div>
<div id="b_pin" rect="160,50,4,4" style="background: #f5c85f"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #fff0bc">BÁNH RĂNG GIỜ</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #fff0bc">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #f5c85f">------------------</text></div>
</scene>
<script>
import { s4a_tooth_wheel_setup, s4a_tooth_wheel_tick } from "clock/s4a-tooth-wheel";
function init() { s4a_tooth_wheel_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_tooth_wheel_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-tooth-wheel.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
