# Nhịp lịch qua tuần

`clock/s4c-moire-week-cycle@0.1.0`

Theo tuần bắt đầu vào thứ Hai, ngày thứ bảy là Chủ nhật; dòng dưới ghi giờ đầy đủ.

## API và thiết lập

`s4c_moire_week_cycle_setup(e: el, detail: el)` nhận hai phần tử chữ (sức chứa 20 và 34 byte), gọi một lần trong `init()`. `s4c_moire_week_cycle_tick()` đọc đồng hồ thật qua `sys/util` và chỉ ghi khi giây đổi. `s4c_moire_week_cycle_test_sample(c: int)` cấp giây trong ngày để kiểm thử, `-1` trả về nguồn đồng hồ thiết bị. Môi trường devkit cấp thời gian mô phỏng; chưa xác nhận đồng bộ thời gian trên thiết bị thật.



## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #14201c"></div>
<div rect="11,10,24,2" style="background: #94c172"></div>
<div rect="157,10,24,2" style="background: #94c172"></div>
<div rect="24,4,144,13"><text style="font-family: pixel8; text-align: center; color: #94c172">MOIRE / WEEK</text></div>
<div rect="11,17,170,26"><text id="showclock" max="20" style="font-family: pixel16; text-align: center; color: #dbebdc">--:--</text></div>
<div rect="12,47,168,13"><text id="detailclock" max="34" style="font-family: pixel8; text-align: center; color: #94c172">CHUA CO GIO</text></div>
</scene>
<script>
import { s4c_moire_week_cycle_setup, s4c_moire_week_cycle_tick } from "clock/s4c-moire-week-cycle";
function init() { s4c_moire_week_cycle_setup(#showclock, #detailclock); }
function update(dt: time) { s4c_moire_week_cycle_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s4c-moire-week-cycle.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
