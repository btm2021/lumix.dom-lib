# Đồng hồ chỉ mục quý giờ

`clock/s3c-quarter-index@0.1.0`

Đánh dấu bốn đoạn 15 phút của mỗi giờ; dòng nhỏ hiển thị số giây chạy trong phút.

## API và thiết lập

- `s3c_quarter_index_setup(main: el, detail: el)`: chọn hai phần tử chữ có dung lượng tương ứng ít nhất 12 và 32 byte.
- `s3c_quarter_index_tick()`: đọc `sys/clock`, chỉ ghi khi giây thay đổi; hiện gạch nếu thiết bị chưa có giờ.
- `s3c_quarter_index_set_sample(c: int)`: truyền 0..86399 giây để kiểm thử/tích hợp; `-1` trả về nguồn giờ thiết bị. Devkit chạy giờ mô phỏng, không xác nhận RTC/NTP phần cứng.



## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #111a15"></div>
<div rect="10,8,26,2" style="background: #81bb91"></div>
<div rect="156,8,26,2" style="background: #81bb91"></div>
<div rect="39,3,114,13"><text style="font-family: pixel8; text-align: center; color: #81bb91">INDEX / QTR</text></div>
<div rect="8,16,176,28"><text id="mainclock" max="12" style="font-family: pixel16; text-align: center; color: #deecd6">--:--</text></div>
<div rect="10,47,172,13"><text id="underclock" max="32" style="font-family: pixel8; text-align: center; color: #81bb91">CHUA CO GIO</text></div>
</scene>
<script>
import { s3c_quarter_index_setup, s3c_quarter_index_tick } from "clock/s3c-quarter-index";
function init() { s3c_quarter_index_setup(#mainclock, #underclock); }
function update(dt: time) { s3c_quarter_index_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s3c-quarter-index.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
