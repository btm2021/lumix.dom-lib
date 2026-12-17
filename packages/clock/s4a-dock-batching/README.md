# GIỜ MẺ · clock/s4a-dock-batching

Số mẻ là số thứ tự từ 00 giờ, mỗi 20 phút. Không gắn với hệ thống quản lý nhà máy.

## API

`s4a_dock_batching_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_dock_batching_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #051812"></div>
<div rect="6,4,180,56" style="background: #133631"></div>
<div rect="16,8,6,3" style="background: #498c6a"></div>
<div rect="27,8,6,3" style="background: #498c6a"></div>
<div rect="38,8,6,3" style="background: #498c6a"></div>
<div rect="49,8,6,3" style="background: #498c6a"></div>
<div rect="60,8,6,3" style="background: #498c6a"></div>
<div rect="71,8,6,3" style="background: #498c6a"></div>
<div rect="82,8,6,3" style="background: #498c6a"></div>
<div rect="93,8,6,3" style="background: #498c6a"></div>
<div rect="104,8,6,3" style="background: #498c6a"></div>
<div rect="115,8,6,3" style="background: #498c6a"></div>
<div rect="126,8,6,3" style="background: #498c6a"></div>
<div rect="137,8,6,3" style="background: #498c6a"></div>
<div rect="148,8,6,3" style="background: #498c6a"></div>
<div rect="159,8,6,3" style="background: #498c6a"></div>
<div rect="170,8,6,3" style="background: #498c6a"></div>
<div rect="11,52,6,2" style="background: #498c6a"></div>
<div rect="26,52,6,2" style="background: #498c6a"></div>
<div rect="41,52,6,2" style="background: #498c6a"></div>
<div rect="56,52,6,2" style="background: #498c6a"></div>
<div rect="71,52,6,2" style="background: #498c6a"></div>
<div rect="86,52,6,2" style="background: #498c6a"></div>
<div rect="101,52,6,2" style="background: #498c6a"></div>
<div rect="116,52,6,2" style="background: #498c6a"></div>
<div rect="131,52,6,2" style="background: #498c6a"></div>
<div rect="146,52,6,2" style="background: #498c6a"></div>
<div rect="161,52,6,2" style="background: #498c6a"></div>
<div rect="176,52,6,2" style="background: #498c6a"></div>
<div id="a_pin" rect="19,6,4,5" style="background: #dcffcc"></div>
<div id="b_pin" rect="18,50,4,5" style="background: #78dfb5"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #dcffcc">GIỜ MẺ</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #dcffcc">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #78dfb5">------------------</text></div>
</scene>
<script>
import { s4a_dock_batching_setup, s4a_dock_batching_tick } from "clock/s4a-dock-batching";
function init() { s4a_dock_batching_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_dock_batching_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-dock-batching.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
