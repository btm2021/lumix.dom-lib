# BẢN GIỜ · clock/s4a-sheet-time

Giây thực kéo vạch đầu trang, ngàm còn lại cho biết chỉ mục phút đang chạy.

## API

`s4a_sheet_time_setup(mainv: el, sidev: el, dota: el, dotb: el)`: hai text và hai ô div không có con làm con trỏ. `s4a_sheet_time_tick()` đọc giây địa phương qua sys/util, chỉ ghi khi giây thay đổi. Khi không có giờ, hiển thị dấu gạch, ẩn con trỏ. Devkit mô phỏng 08:00:00 rồi tăng theo thời gian cảnh, không phải giờ thiết bị thực.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #081226"></div>
<div rect="6,4,180,56" style="background: #20395a"></div>
<div rect="10,8,171,2" style="background: #426989"></div>
<div rect="10,52,171,2" style="background: #426989"></div>
<div rect="11,8,2,15" style="background: #426989"></div>
<div rect="178,41,2,13" style="background: #426989"></div>
<div rect="28,54,2,3" style="background: #426989"></div>
<div rect="44,54,2,3" style="background: #426989"></div>
<div rect="60,54,2,3" style="background: #426989"></div>
<div rect="76,54,2,3" style="background: #426989"></div>
<div rect="92,54,2,3" style="background: #426989"></div>
<div rect="108,54,2,3" style="background: #426989"></div>
<div rect="124,54,2,3" style="background: #426989"></div>
<div rect="140,54,2,3" style="background: #426989"></div>
<div rect="156,54,2,3" style="background: #426989"></div>
<div id="a_pin" rect="12,6,5,5" style="background: #dbf3ff"></div>
<div id="b_pin" rect="174,50,6,5" style="background: #74c6fb"></div>
<div rect="17,6,158,12"><text style="font-family: pixel8; text-align: center; color: #dbf3ff">BẢN GIỜ</text></div>
<div rect="22,19,148,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #dbf3ff">88:88:88</text></div>
<div rect="22,43,148,13"><text id="sidev" style="font-family: pixel8; text-align: center; color: #74c6fb">------------------</text></div>
</scene>
<script>
import { s4a_sheet_time_setup, s4a_sheet_time_tick } from "clock/s4a-sheet-time";
function init() { s4a_sheet_time_setup(#readout,#sidev,#a_pin,#b_pin); }
function update(dt: time) { s4a_sheet_time_tick(); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/clock-s4a-sheet-time.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.
