# GIỜ LÒ XO · clock/s4a-spring-chronometer

Lò xo minh họa ép theo nửa phút rồi hồi; nhịp bắt đầu mỗi phút thật của card.

## API

`s4a_spring_chronometer_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_spring_chronometer_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #051812"></div>
<div rect="6,4,180,56" style="background: #133631"></div>
<div rect="21,51,5,2" style="background: #498c6a"></div>
<div rect="33,53,5,2" style="background: #498c6a"></div>
<div rect="45,51,5,2" style="background: #498c6a"></div>
<div rect="57,53,5,2" style="background: #498c6a"></div>
<div rect="69,51,5,2" style="background: #498c6a"></div>
<div rect="81,53,5,2" style="background: #498c6a"></div>
<div rect="93,51,5,2" style="background: #498c6a"></div>
<div rect="105,53,5,2" style="background: #498c6a"></div>
<div rect="117,51,5,2" style="background: #498c6a"></div>
<div rect="129,53,5,2" style="background: #498c6a"></div>
<div rect="141,51,5,2" style="background: #498c6a"></div>
<div rect="153,53,5,2" style="background: #498c6a"></div>
<div rect="165,51,5,2" style="background: #498c6a"></div>
<div rect="12,8,48,3" style="background: #498c6a"></div>
<div rect="132,8,48,3" style="background: #498c6a"></div>
<div id="a_pin" rect="25,50,4,5" style="background: #dcffcc"></div>
<div id="b_pin" rect="165,51,4,4" style="background: #78dfb5"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #dcffcc">GIỜ LÒ XO</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #dcffcc">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #78dfb5">------------------</text></div>
</scene>
<script>
import { s4a_spring_chronometer_setup, s4a_spring_chronometer_tick } from "clock/s4a-spring-chronometer";
function init() { s4a_spring_chronometer_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_spring_chronometer_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-spring-chronometer.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
