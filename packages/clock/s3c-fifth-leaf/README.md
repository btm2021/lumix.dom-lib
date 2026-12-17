# Đồng hồ nhịp năm phút

`clock/s3c-fifth-leaf@0.1.0`

Hiển thị phút hiện tại trong khối năm phút để nhìn nhanh thời gian còn lại trước mốc lịch.

## API và thiết lập

- `s3c_fifth_leaf_setup(main: el, detail: el)`: chọn hai phần tử chữ có dung lượng tương ứng ít nhất 12 và 32 byte.
- `s3c_fifth_leaf_tick()`: đọc `sys/clock`, chỉ ghi khi giây thay đổi; hiện gạch nếu thiết bị chưa có giờ.
- `s3c_fifth_leaf_set_sample(c: int)`: truyền 0..86399 giây để kiểm thử/tích hợp; `-1` trả về nguồn giờ thiết bị. Devkit chạy giờ mô phỏng, không xác nhận RTC/NTP phần cứng.



## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #120f1e"></div>
<div rect="10,8,26,2" style="background: #b79ad4"></div>
<div rect="156,8,26,2" style="background: #b79ad4"></div>
<div rect="39,3,114,13"><text style="font-family: pixel8; text-align: center; color: #b79ad4">LEAF / FIVE</text></div>
<div rect="8,16,176,28"><text id="mainclock" max="12" style="font-family: pixel16; text-align: center; color: #e9dcf7">--:--</text></div>
<div rect="10,47,172,13"><text id="underclock" max="32" style="font-family: pixel8; text-align: center; color: #b79ad4">CHUA CO GIO</text></div>
</scene>
<script>
import { s3c_fifth_leaf_setup, s3c_fifth_leaf_tick } from "clock/s3c-fifth-leaf";
function init() { s3c_fifth_leaf_setup(#mainclock, #underclock); }
function update(dt: time) { s3c_fifth_leaf_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s3c-fifth-leaf.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
