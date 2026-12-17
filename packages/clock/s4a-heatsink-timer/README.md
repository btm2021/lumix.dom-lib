# GIỜ TẢN NHIỆT · clock/s4a-heatsink-timer

Cánh nhấn tản nhiệt chỉ một nấc đang chạy; dòng phụ cho biết số giây còn lại tới phút tiếp theo. Không đọc nhiệt độ.

## API

`s4a_heatsink_timer_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_heatsink_timer_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #180910"></div>
<div rect="6,4,180,56" style="background: #3c202b"></div>
<div rect="12,8,4,4" style="background: #ad5149"></div>
<div rect="21,10,4,4" style="background: #ad5149"></div>
<div rect="30,8,4,4" style="background: #ad5149"></div>
<div rect="39,10,4,4" style="background: #ad5149"></div>
<div rect="48,8,4,4" style="background: #ad5149"></div>
<div rect="57,10,4,4" style="background: #ad5149"></div>
<div rect="66,8,4,4" style="background: #ad5149"></div>
<div rect="75,10,4,4" style="background: #ad5149"></div>
<div rect="84,8,4,4" style="background: #ad5149"></div>
<div rect="93,10,4,4" style="background: #ad5149"></div>
<div rect="102,8,4,4" style="background: #ad5149"></div>
<div rect="111,10,4,4" style="background: #ad5149"></div>
<div rect="120,8,4,4" style="background: #ad5149"></div>
<div rect="129,10,4,4" style="background: #ad5149"></div>
<div rect="138,8,4,4" style="background: #ad5149"></div>
<div rect="147,10,4,4" style="background: #ad5149"></div>
<div rect="156,8,4,4" style="background: #ad5149"></div>
<div rect="165,10,4,4" style="background: #ad5149"></div>
<div rect="174,8,4,4" style="background: #ad5149"></div>
<div rect="12,50,4,4" style="background: #ad5149"></div>
<div rect="21,48,4,4" style="background: #ad5149"></div>
<div rect="30,50,4,4" style="background: #ad5149"></div>
<div rect="39,48,4,4" style="background: #ad5149"></div>
<div rect="48,50,4,4" style="background: #ad5149"></div>
<div rect="57,48,4,4" style="background: #ad5149"></div>
<div rect="66,50,4,4" style="background: #ad5149"></div>
<div rect="75,48,4,4" style="background: #ad5149"></div>
<div rect="84,50,4,4" style="background: #ad5149"></div>
<div rect="93,48,4,4" style="background: #ad5149"></div>
<div rect="102,50,4,4" style="background: #ad5149"></div>
<div rect="111,48,4,4" style="background: #ad5149"></div>
<div rect="120,50,4,4" style="background: #ad5149"></div>
<div rect="129,48,4,4" style="background: #ad5149"></div>
<div rect="138,50,4,4" style="background: #ad5149"></div>
<div rect="147,48,4,4" style="background: #ad5149"></div>
<div rect="156,50,4,4" style="background: #ad5149"></div>
<div rect="165,48,4,4" style="background: #ad5149"></div>
<div rect="174,50,4,4" style="background: #ad5149"></div>
<div id="a_pin" rect="13,6,4,5" style="background: #ffdbbf"></div>
<div id="b_pin" rect="176,50,4,5" style="background: #ec835d"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #ffdbbf">GIỜ TẢN NHIỆT</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #ffdbbf">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #ec835d">------------------</text></div>
</scene>
<script>
import { s4a_heatsink_timer_setup, s4a_heatsink_timer_tick } from "clock/s4a-heatsink-timer";
function init() { s4a_heatsink_timer_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_heatsink_timer_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-heatsink-timer.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
