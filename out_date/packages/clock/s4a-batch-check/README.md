# MÃ CA GIỜ · clock/s4a-batch-check

Dùng tổng có trọng số của giờ/phút/giây để đối chiếu khi hai bảng đọc khác nhau. Đây là dấu kiểm, không xác thực bảo mật.

## API

`s4a_batch_check_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_batch_check_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #150d13"></div>
<div rect="6,4,180,56" style="background: #34243b"></div>
<div rect="24,8,8,3" style="background: #a05a46"></div>
<div rect="38,8,8,3" style="background: #a05a46"></div>
<div rect="52,8,8,3" style="background: #a05a46"></div>
<div rect="66,8,8,3" style="background: #a05a46"></div>
<div rect="80,8,8,3" style="background: #a05a46"></div>
<div rect="94,8,8,3" style="background: #a05a46"></div>
<div rect="108,8,8,3" style="background: #a05a46"></div>
<div rect="122,8,8,3" style="background: #a05a46"></div>
<div rect="136,8,8,3" style="background: #a05a46"></div>
<div rect="150,8,8,3" style="background: #a05a46"></div>
<div rect="164,8,8,3" style="background: #a05a46"></div>
<div rect="11,53,61,2" style="background: #a05a46"></div>
<div rect="119,53,61,2" style="background: #a05a46"></div>
<div id="a_pin" rect="28,6,4,5" style="background: #fbe3a9"></div>
<div id="b_pin" rect="171,5,6,6" style="background: #f4a770"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #fbe3a9">MÃ CA GIỜ</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #fbe3a9">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #f4a770">------------------</text></div>
</scene>
<script>
import { s4a_batch_check_setup, s4a_batch_check_tick } from "clock/s4a-batch-check";
function init() { s4a_batch_check_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_batch_check_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-batch-check.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
