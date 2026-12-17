# Dải giây bốn sắc

`clock/s4c-loom-second-colour@0.1.0`

Mỗi 15 giây, dòng phụ đổi sắc theo nấc hổ phách, ngọc, xanh lam rồi tím.

## API và thiết lập

`s4c_loom_second_colour_setup(e: el, detail: el)` nhận hai phần tử chữ (sức chứa 20 và 34 byte), gọi một lần trong `init()`. `s4c_loom_second_colour_tick()` đọc đồng hồ thật qua `sys/util` và chỉ ghi khi giây đổi. `s4c_loom_second_colour_test_sample(c: int)` cấp giây trong ngày để kiểm thử, `-1` trả về nguồn đồng hồ thiết bị. Môi trường devkit cấp thời gian mô phỏng; chưa xác nhận đồng bộ thời gian trên thiết bị thật.



## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #19131a"></div>
<div rect="8,6,2,49" style="background: #cf8fc9"></div>
<div rect="182,8,2,47" style="background: #cf8fc9"></div>
<div rect="24,4,144,13"><text style="font-family: pixel8; text-align: center; color: #cf8fc9">LOOM / TINT</text></div>
<div rect="11,17,170,26"><text id="showclock" max="20" style="font-family: pixel16; text-align: center; color: #f2e0f1">--:--</text></div>
<div rect="12,47,168,13"><text id="detailclock" max="34" style="font-family: pixel8; text-align: center; color: #cf8fc9">CHUA CO GIO</text></div>
</scene>
<script>
import { s4c_loom_second_colour_setup, s4c_loom_second_colour_tick } from "clock/s4c-loom-second-colour";
function init() { s4c_loom_second_colour_setup(#showclock, #detailclock); }
function update(dt: time) { s4c_loom_second_colour_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s4c-loom-second-colour.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
