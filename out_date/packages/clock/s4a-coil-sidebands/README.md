# DẢI GIỜ CUỘN · clock/s4a-coil-sidebands

Hai cọc cuộn cảm hiện mức giây lên xuống quanh trường giờ. Giá trị không đại diện dòng điện đo được.

## API

`s4a_coil_sidebands_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_coil_sidebands_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #051812"></div>
<div rect="6,4,180,56" style="background: #133631"></div>
<div rect="9,8,8,4" style="background: #498c6a"></div>
<div rect="9,15,8,4" style="background: #498c6a"></div>
<div rect="9,22,8,4" style="background: #498c6a"></div>
<div rect="9,29,8,4" style="background: #498c6a"></div>
<div rect="9,36,8,4" style="background: #498c6a"></div>
<div rect="9,43,8,4" style="background: #498c6a"></div>
<div rect="9,50,8,4" style="background: #498c6a"></div>
<div rect="9,57,8,4" style="background: #498c6a"></div>
<div rect="176,8,8,4" style="background: #498c6a"></div>
<div rect="176,15,8,4" style="background: #498c6a"></div>
<div rect="176,22,8,4" style="background: #498c6a"></div>
<div rect="176,29,8,4" style="background: #498c6a"></div>
<div rect="176,36,8,4" style="background: #498c6a"></div>
<div rect="176,43,8,4" style="background: #498c6a"></div>
<div rect="176,50,8,4" style="background: #498c6a"></div>
<div rect="176,57,8,4" style="background: #498c6a"></div>
<div id="a_pin" rect="9,30,7,4" style="background: #dcffcc"></div>
<div id="b_pin" rect="176,30,7,4" style="background: #78dfb5"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #dcffcc">DẢI GIỜ CUỘN</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #dcffcc">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #78dfb5">------------------</text></div>
</scene>
<script>
import { s4a_coil_sidebands_setup, s4a_coil_sidebands_tick } from "clock/s4a-coil-sidebands";
function init() { s4a_coil_sidebands_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_coil_sidebands_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-coil-sidebands.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
