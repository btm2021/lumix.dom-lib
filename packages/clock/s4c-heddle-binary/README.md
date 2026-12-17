# Nhịp nhị phân go dệt

`clock/s4c-heddle-binary@0.1.0`

Sáu ô chữ số diễn tả giây theo cơ số 2, thứ tự 32 đến 1. Dòng giờ vẫn dùng định dạng quen thuộc.

## API và thiết lập

`s4c_heddle_binary_setup(e: el, detail: el)` nhận hai phần tử chữ (sức chứa 20 và 34 byte), gọi một lần trong `init()`. `s4c_heddle_binary_tick()` đọc đồng hồ thật qua `sys/util` và chỉ ghi khi giây đổi. `s4c_heddle_binary_test_sample(c: int)` cấp giây trong ngày để kiểm thử, `-1` trả về nguồn đồng hồ thiết bị. Môi trường devkit cấp thời gian mô phỏng; chưa xác nhận đồng bộ thời gian trên thiết bị thật.



## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #14171b"></div>
<div rect="8,6,2,49" style="background: #83b2d2"></div>
<div rect="182,8,2,47" style="background: #83b2d2"></div>
<div rect="24,4,144,13"><text style="font-family: pixel8; text-align: center; color: #83b2d2">HEDDLE / BIN</text></div>
<div rect="11,17,170,26"><text id="showclock" max="20" style="font-family: pixel16; text-align: center; color: #dce9f5">--:--</text></div>
<div rect="12,47,168,13"><text id="detailclock" max="34" style="font-family: pixel8; text-align: center; color: #83b2d2">CHUA CO GIO</text></div>
</scene>
<script>
import { s4c_heddle_binary_setup, s4c_heddle_binary_tick } from "clock/s4c-heddle-binary";
function init() { s4c_heddle_binary_setup(#showclock, #detailclock); }
function update(dt: time) { s4c_heddle_binary_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s4c-heddle-binary.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
