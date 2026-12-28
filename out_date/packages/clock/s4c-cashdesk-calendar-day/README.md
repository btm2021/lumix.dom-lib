# Ngày quầy thanh toán

`clock/s4c-cashdesk-calendar-day@0.1.0`

Dòng trên lấy ngày và tháng thật từ thiết bị. Nếu thiếu lịch, hiện gạch thay vì lấy ngày ảnh mẫu.

## API và thiết lập

`s4c_cashdesk_calendar_day_setup(e: el, detail: el)` nhận hai phần tử chữ (sức chứa 20 và 34 byte), gọi một lần trong `init()`. `s4c_cashdesk_calendar_day_tick()` đọc đồng hồ thật qua `sys/util` và chỉ ghi khi giây đổi. `s4c_cashdesk_calendar_day_test_sample(c: int)` cấp giây trong ngày để kiểm thử, `-1` trả về nguồn đồng hồ thiết bị. Môi trường devkit cấp thời gian mô phỏng; chưa xác nhận đồng bộ thời gian trên thiết bị thật.



## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #191611"></div>
<div rect="12,44,168,2" style="background: #d5b178"></div>
<div rect="24,4,144,13"><text style="font-family: pixel8; text-align: center; color: #d5b178">CASH / CAL</text></div>
<div rect="11,17,170,26"><text id="showclock" max="20" style="font-family: pixel16; text-align: center; color: #f4eacc">--:--</text></div>
<div rect="12,47,168,13"><text id="detailclock" max="34" style="font-family: pixel8; text-align: center; color: #d5b178">CHUA CO GIO</text></div>
</scene>
<script>
import { s4c_cashdesk_calendar_day_setup, s4c_cashdesk_calendar_day_tick } from "clock/s4c-cashdesk-calendar-day";
function init() { s4c_cashdesk_calendar_day_setup(#showclock, #detailclock); }
function update(dt: time) { s4c_cashdesk_calendar_day_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s4c-cashdesk-calendar-day.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
