# Đồng hồ cửa giao ca

`clock/s3c-workday-window@0.1.0`

Báo sớm hay muộn so với mốc mở cửa cố định. Tham số là phút từ đầu ngày: 480 = 08:00.

## API và thiết lập

- `s3c_workday_window_setup(main: el, detail: el, offsetIn: int)`: chọn hai phần tử chữ có dung lượng tương ứng ít nhất 12 và 32 byte.
- `s3c_workday_window_tick()`: đọc `sys/clock`, chỉ ghi khi giây thay đổi; hiện gạch nếu thiết bị chưa có giờ.
- `s3c_workday_window_set_sample(c: int)`: truyền 0..86399 giây để kiểm thử/tích hợp; `-1` trả về nguồn giờ thiết bị. Devkit chạy giờ mô phỏng, không xác nhận RTC/NTP phần cứng.

- `offset`: Giờ mở (phút từ 00:00), mặc định `480` (từ `0` đến `1439`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #16191a"></div>
<div rect="10,8,26,2" style="background: #87baac"></div>
<div rect="156,8,26,2" style="background: #87baac"></div>
<div rect="39,3,114,13"><text style="font-family: pixel8; text-align: center; color: #87baac">STUDIO / SHIFT</text></div>
<div rect="8,16,176,28"><text id="mainclock" max="12" style="font-family: pixel16; text-align: center; color: #e0e9e6">--:--</text></div>
<div rect="10,47,172,13"><text id="underclock" max="32" style="font-family: pixel8; text-align: center; color: #87baac">CHUA CO GIO</text></div>
</scene>
<script>
import { s3c_workday_window_setup, s3c_workday_window_tick } from "clock/s3c-workday-window";
function init() { s3c_workday_window_setup(#mainclock, #underclock, 480); }
function update(dt: time) { s3c_workday_window_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s3c-workday-window.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
