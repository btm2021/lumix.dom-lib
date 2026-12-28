# GIỜ TRỤC QUAY · clock/s4a-lathe-encoder

Vạch đọc trục giả lập bắt đầu ở giây 00 và lệch nửa vòng so với thước đối diện.

## API

`s4a_lathe_encoder_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_lathe_encoder_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #081226"></div>
<div rect="6,4,180,56" style="background: #20395a"></div>
<div rect="11,9,169,2" style="background: #426989"></div>
<div rect="11,51,169,2" style="background: #426989"></div>
<div rect="15,8,2,4" style="background: #426989"></div>
<div rect="33,8,2,4" style="background: #426989"></div>
<div rect="51,8,2,4" style="background: #426989"></div>
<div rect="69,8,2,4" style="background: #426989"></div>
<div rect="87,8,2,4" style="background: #426989"></div>
<div rect="105,8,2,4" style="background: #426989"></div>
<div rect="123,8,2,4" style="background: #426989"></div>
<div rect="141,8,2,4" style="background: #426989"></div>
<div rect="159,8,2,4" style="background: #426989"></div>
<div rect="177,8,2,4" style="background: #426989"></div>
<div id="a_pin" rect="18,7,3,6" style="background: #dbf3ff"></div>
<div id="b_pin" rect="18,49,3,6" style="background: #74c6fb"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #dbf3ff">GIỜ TRỤC QUAY</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #dbf3ff">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #74c6fb">------------------</text></div>
</scene>
<script>
import { s4a_lathe_encoder_setup, s4a_lathe_encoder_tick } from "clock/s4a-lathe-encoder";
function init() { s4a_lathe_encoder_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_lathe_encoder_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-lathe-encoder.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
