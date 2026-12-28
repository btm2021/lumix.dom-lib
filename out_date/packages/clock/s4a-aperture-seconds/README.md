# GIỜ KHẨU ĐỘ · clock/s4a-aperture-seconds

Vị trí khẩu độ lùi rồi đổi hướng ở giữa phút; có chỉ mục bậc để nhìn rõ khi đèn ngoài trời mạnh.

## API

`s4a_aperture_seconds_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_aperture_seconds_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #0a0d23"></div>
<div rect="6,4,180,56" style="background: #302750"></div>
<div rect="9,8,33,5" style="background: #664e98"></div>
<div rect="148,8,33,5" style="background: #664e98"></div>
<div rect="9,50,33,5" style="background: #664e98"></div>
<div rect="148,50,33,5" style="background: #664e98"></div>
<div id="a_pin" rect="17,8,4,5" style="background: #f3dcff"></div>
<div id="b_pin" rect="171,50,4,5" style="background: #b18cf2"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #f3dcff">GIỜ KHẨU ĐỘ</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #f3dcff">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #b18cf2">------------------</text></div>
</scene>
<script>
import { s4a_aperture_seconds_setup, s4a_aperture_seconds_tick } from "clock/s4a-aperture-seconds";
function init() { s4a_aperture_seconds_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_aperture_seconds_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-aperture-seconds.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
