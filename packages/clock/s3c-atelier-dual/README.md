# Đồng hồ hai địa danh

`clock/s3c-atelier-dual@0.1.0`

Dòng chính lấy giờ thiết bị. Dòng phụ cộng hoặc trừ số phút do người làm cảnh cấp. Đây là độ lệch cố định, không tự điều chỉnh DST.

## API và thiết lập

- `s3c_atelier_dual_setup(main: el, detail: el, offsetIn: int)`: chọn hai phần tử chữ có dung lượng tương ứng ít nhất 12 và 32 byte.
- `s3c_atelier_dual_tick()`: đọc `sys/clock`, chỉ ghi khi giây thay đổi; hiện gạch nếu thiết bị chưa có giờ.
- `s3c_atelier_dual_set_sample(c: int)`: truyền 0..86399 giây để kiểm thử/tích hợp; `-1` trả về nguồn giờ thiết bị. Devkit chạy giờ mô phỏng, không xác nhận RTC/NTP phần cứng.

- `offset`: Độ lệch giờ phụ (phút), mặc định `180` (từ `-720` đến `840`).

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #1a1113"></div>
<div rect="10,8,26,2" style="background: #c7837e"></div>
<div rect="156,8,26,2" style="background: #c7837e"></div>
<div rect="39,3,114,13"><text style="font-family: pixel8; text-align: center; color: #c7837e">ATELIER / 02</text></div>
<div rect="8,16,176,28"><text id="mainclock" max="12" style="font-family: pixel16; text-align: center; color: #f3d6c4">--:--</text></div>
<div rect="10,47,172,13"><text id="underclock" max="32" style="font-family: pixel8; text-align: center; color: #c7837e">CHUA CO GIO</text></div>
</scene>
<script>
import { s3c_atelier_dual_setup, s3c_atelier_dual_tick } from "clock/s3c-atelier-dual";
function init() { s3c_atelier_dual_setup(#mainclock, #underclock, 180); }
function update(dt: time) { s3c_atelier_dual_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s3c-atelier-dual.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
