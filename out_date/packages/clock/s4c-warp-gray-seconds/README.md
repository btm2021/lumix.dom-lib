# Giây mã Gray

`clock/s4c-warp-gray-seconds@0.1.0`

Dòng nhỏ ghi sáu bit mã Gray của số giây. Từ giây 0 đến 59, mỗi giây tiếp liền chỉ đổi một bit.

## API và thiết lập

`s4c_warp_gray_seconds_setup(e: el, detail: el)` nhận hai phần tử chữ (sức chứa 20 và 34 byte), gọi một lần trong `init()`. `s4c_warp_gray_seconds_tick()` đọc đồng hồ thật qua `sys/util` và chỉ ghi khi giây đổi. `s4c_warp_gray_seconds_test_sample(c: int)` cấp giây trong ngày để kiểm thử, `-1` trả về nguồn đồng hồ thiết bị. Môi trường devkit cấp thời gian mô phỏng; chưa xác nhận đồng bộ thời gian trên thiết bị thật.



## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #17131f"></div>
<div rect="12,44,168,2" style="background: #ae8bc8"></div>
<div rect="24,4,144,13"><text style="font-family: pixel8; text-align: center; color: #ae8bc8">WARP / GRAY</text></div>
<div rect="11,17,170,26"><text id="showclock" max="20" style="font-family: pixel16; text-align: center; color: #f1e1f9">--:--</text></div>
<div rect="12,47,168,13"><text id="detailclock" max="34" style="font-family: pixel8; text-align: center; color: #ae8bc8">CHUA CO GIO</text></div>
</scene>
<script>
import { s4c_warp_gray_seconds_setup, s4c_warp_gray_seconds_tick } from "clock/s4c-warp-gray-seconds";
function init() { s4c_warp_gray_seconds_setup(#showclock, #detailclock); }
function update(dt: time) { s4c_warp_gray_seconds_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s4c-warp-gray-seconds.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
