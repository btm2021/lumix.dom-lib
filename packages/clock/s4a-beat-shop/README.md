# NHỊP XƯỞNG · clock/s4a-beat-shop

Nhịp 1–4 lấy từ giây card, cùng số chu kỳ bốn giây trong phút. Không đồng bộ theo nhạc ngoài.

## API

`s4a_beat_shop_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_beat_shop_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #150d13"></div>
<div rect="6,4,180,56" style="background: #34243b"></div>
<div rect="18,8,21,3" style="background: #a05a46"></div>
<div rect="61,8,21,3" style="background: #a05a46"></div>
<div rect="104,8,21,3" style="background: #a05a46"></div>
<div rect="147,8,21,3" style="background: #a05a46"></div>
<div rect="21,53,5,2" style="background: #a05a46"></div>
<div rect="31,53,5,2" style="background: #a05a46"></div>
<div rect="41,53,5,2" style="background: #a05a46"></div>
<div rect="51,53,5,2" style="background: #a05a46"></div>
<div rect="61,53,5,2" style="background: #a05a46"></div>
<div rect="71,53,5,2" style="background: #a05a46"></div>
<div rect="81,53,5,2" style="background: #a05a46"></div>
<div rect="91,53,5,2" style="background: #a05a46"></div>
<div rect="101,53,5,2" style="background: #a05a46"></div>
<div rect="111,53,5,2" style="background: #a05a46"></div>
<div rect="121,53,5,2" style="background: #a05a46"></div>
<div rect="131,53,5,2" style="background: #a05a46"></div>
<div rect="141,53,5,2" style="background: #a05a46"></div>
<div rect="151,53,5,2" style="background: #a05a46"></div>
<div rect="161,53,5,2" style="background: #a05a46"></div>
<div id="a_pin" rect="22,6,5,6" style="background: #fbe3a9"></div>
<div id="b_pin" rect="22,50,4,5" style="background: #f4a770"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #fbe3a9">NHỊP XƯỞNG</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #fbe3a9">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #f4a770">------------------</text></div>
</scene>
<script>
import { s4a_beat_shop_setup, s4a_beat_shop_tick } from "clock/s4a-beat-shop";
function init() { s4a_beat_shop_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_beat_shop_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-beat-shop.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
