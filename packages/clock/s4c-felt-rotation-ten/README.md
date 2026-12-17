# Đồng hồ khung mười phút

`clock/s4c-felt-rotation-ten@0.1.0`

Dòng nhỏ đánh số khung mười phút và báo phút giây còn lại tới cạnh sau.

## API và thiết lập

`s4c_felt_rotation_ten_setup(e: el, detail: el)` nhận hai phần tử chữ (sức chứa 20 và 34 byte), gọi một lần trong `init()`. `s4c_felt_rotation_ten_tick()` đọc đồng hồ thật qua `sys/util` và chỉ ghi khi giây đổi. `s4c_felt_rotation_ten_test_sample(c: int)` cấp giây trong ngày để kiểm thử, `-1` trả về nguồn đồng hồ thiết bị. Môi trường devkit cấp thời gian mô phỏng; chưa xác nhận đồng bộ thời gian trên thiết bị thật.



## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #111c18"></div>
<div rect="15,10,24,2" style="background: #86b184"></div>
<div rect="153,10,24,2" style="background: #86b184"></div>
<div rect="24,4,144,13"><text style="font-family: pixel8; text-align: center; color: #86b184">FELT / TEN</text></div>
<div rect="11,17,170,26"><text id="showclock" max="20" style="font-family: pixel16; text-align: center; color: #e7edcc">--:--</text></div>
<div rect="12,47,168,13"><text id="detailclock" max="34" style="font-family: pixel8; text-align: center; color: #86b184">CHUA CO GIO</text></div>
</scene>
<script>
import { s4c_felt_rotation_ten_setup, s4c_felt_rotation_ten_tick } from "clock/s4c-felt-rotation-ten";
function init() { s4c_felt_rotation_ten_setup(#showclock, #detailclock); }
function update(dt: time) { s4c_felt_rotation_ten_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s4c-felt-rotation-ten.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
