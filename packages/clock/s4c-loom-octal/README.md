# Đồng hồ cơ số tám

`clock/s4c-loom-octal@0.1.0`

Dòng lớn dùng cơ số 8. Dòng phụ ghi giờ phút giây hệ 10 để tránh đọc nhầm.

## API và thiết lập

`s4c_loom_octal_setup(e: el, detail: el)` nhận hai phần tử chữ (sức chứa 20 và 34 byte), gọi một lần trong `init()`. `s4c_loom_octal_tick()` đọc đồng hồ thật qua `sys/util` và chỉ ghi khi giây đổi. `s4c_loom_octal_test_sample(c: int)` cấp giây trong ngày để kiểm thử, `-1` trả về nguồn đồng hồ thiết bị. Môi trường devkit cấp thời gian mô phỏng; chưa xác nhận đồng bộ thời gian trên thiết bị thật.



## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #102021"></div>
<div rect="8,16,3,26" style="background: #79b4a9"></div>
<div rect="24,4,144,13"><text style="font-family: pixel8; text-align: center; color: #79b4a9">LOOM / OCTAL</text></div>
<div rect="11,17,170,26"><text id="showclock" max="20" style="font-family: pixel16; text-align: right; color: #d7ece6">--:--</text></div>
<div rect="12,47,168,13"><text id="detailclock" max="34" style="font-family: pixel8; text-align: center; color: #79b4a9">CHUA CO GIO</text></div>
</scene>
<script>
import { s4c_loom_octal_setup, s4c_loom_octal_tick } from "clock/s4c-loom-octal";
function init() { s4c_loom_octal_setup(#showclock, #detailclock); }
function update(dt: time) { s4c_loom_octal_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s4c-loom-octal.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
