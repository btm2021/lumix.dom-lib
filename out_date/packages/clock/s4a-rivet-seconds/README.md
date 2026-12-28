# CHỐT GIÂY · clock/s4a-rivet-seconds

Mười hai đinh chỉ nhóm 5 giây. Vị trí đối diện dịch ngược để có thể đọc các nấc trong khi trời sáng.

## API

`s4a_rivet_seconds_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_rivet_seconds_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #180910"></div>
<div rect="6,4,180,56" style="background: #3c202b"></div>
<div rect="13,8,6,3" style="background: #ad5149"></div>
<div rect="27,8,6,3" style="background: #ad5149"></div>
<div rect="41,8,6,3" style="background: #ad5149"></div>
<div rect="55,8,6,3" style="background: #ad5149"></div>
<div rect="69,8,6,3" style="background: #ad5149"></div>
<div rect="83,8,6,3" style="background: #ad5149"></div>
<div rect="97,8,6,3" style="background: #ad5149"></div>
<div rect="111,8,6,3" style="background: #ad5149"></div>
<div rect="125,8,6,3" style="background: #ad5149"></div>
<div rect="139,8,6,3" style="background: #ad5149"></div>
<div rect="153,8,6,3" style="background: #ad5149"></div>
<div rect="167,8,6,3" style="background: #ad5149"></div>
<div rect="13,52,6,3" style="background: #ad5149"></div>
<div rect="27,52,6,3" style="background: #ad5149"></div>
<div rect="41,52,6,3" style="background: #ad5149"></div>
<div rect="55,52,6,3" style="background: #ad5149"></div>
<div rect="69,52,6,3" style="background: #ad5149"></div>
<div rect="83,52,6,3" style="background: #ad5149"></div>
<div rect="97,52,6,3" style="background: #ad5149"></div>
<div rect="111,52,6,3" style="background: #ad5149"></div>
<div rect="125,52,6,3" style="background: #ad5149"></div>
<div rect="139,52,6,3" style="background: #ad5149"></div>
<div rect="153,52,6,3" style="background: #ad5149"></div>
<div rect="167,52,6,3" style="background: #ad5149"></div>
<div id="a_pin" rect="14,6,4,5" style="background: #ffdbbf"></div>
<div id="b_pin" rect="168,50,4,5" style="background: #ec835d"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #ffdbbf">CHỐT GIÂY</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #ffdbbf">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #ec835d">------------------</text></div>
</scene>
<script>
import { s4a_rivet_seconds_setup, s4a_rivet_seconds_tick } from "clock/s4a-rivet-seconds";
function init() { s4a_rivet_seconds_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_rivet_seconds_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-rivet-seconds.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
