# Ca dệt ba giờ

`clock/s4c-twill-shift-three@0.1.0`

Chia một ngày thành tám ca ba giờ. Phút và giây đã qua của ca hiện ở dòng nhỏ.

## API và thiết lập

`s4c_twill_shift_three_setup(e: el, detail: el)` nhận hai phần tử chữ (sức chứa 20 và 34 byte), gọi một lần trong `init()`. `s4c_twill_shift_three_tick()` đọc đồng hồ thật qua `sys/util` và chỉ ghi khi giây đổi. `s4c_twill_shift_three_test_sample(c: int)` cấp giây trong ngày để kiểm thử, `-1` trả về nguồn đồng hồ thiết bị. Môi trường devkit cấp thời gian mô phỏng; chưa xác nhận đồng bộ thời gian trên thiết bị thật.



## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #171813"></div>
<div rect="8,6,2,49" style="background: #9ec388"></div>
<div rect="182,8,2,47" style="background: #9ec388"></div>
<div rect="24,4,144,13"><text style="font-family: pixel8; text-align: center; color: #9ec388">TWILL / SHIFT</text></div>
<div rect="11,17,170,26"><text id="showclock" max="20" style="font-family: pixel16; text-align: center; color: #e8e8c9">--:--</text></div>
<div rect="12,47,168,13"><text id="detailclock" max="34" style="font-family: pixel8; text-align: center; color: #9ec388">CHUA CO GIO</text></div>
</scene>
<script>
import { s4c_twill_shift_three_setup, s4c_twill_shift_three_tick } from "clock/s4c-twill-shift-three";
function init() { s4c_twill_shift_three_setup(#showclock, #detailclock); }
function update(dt: time) { s4c_twill_shift_three_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s4c-twill-shift-three.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
