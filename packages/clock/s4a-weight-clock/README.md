# TẠ GIỜ · clock/s4a-weight-clock

Hai tạ đối xứng phản số giây trong phút; là đồ họa đồng hồ, không dùng cân hoặc cảm biến.

## API

`s4a_weight_clock_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_weight_clock_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #150d13"></div>
<div rect="6,4,180,56" style="background: #34243b"></div>
<div rect="12,11,2,45" style="background: #a05a46"></div>
<div rect="179,11,2,45" style="background: #a05a46"></div>
<div rect="10,10,8,2" style="background: #a05a46"></div>
<div rect="174,54,8,2" style="background: #a05a46"></div>
<div id="a_pin" rect="11,14,6,4" style="background: #fbe3a9"></div>
<div id="b_pin" rect="176,50,6,4" style="background: #f4a770"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #fbe3a9">TẠ GIỜ</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #fbe3a9">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #f4a770">------------------</text></div>
</scene>
<script>
import { s4a_weight_clock_setup, s4a_weight_clock_tick } from "clock/s4a-weight-clock";
function init() { s4a_weight_clock_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_weight_clock_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-weight-clock.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
