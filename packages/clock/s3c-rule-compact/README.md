# Đồng hồ vạch đồng phân đoạn

`clock/s3c-rule-compact@0.1.0`

Đặt đầy đủ HH–MM–SS trên một dòng có nét phân cách không nháy. Dòng phụ là số giây từ đầu ngày.

## API và thiết lập

- `s3c_rule_compact_setup(main: el, detail: el)`: chọn hai phần tử chữ có dung lượng tương ứng ít nhất 12 và 32 byte.
- `s3c_rule_compact_tick()`: đọc `sys/clock`, chỉ ghi khi giây thay đổi; hiện gạch nếu thiết bị chưa có giờ.
- `s3c_rule_compact_set_sample(c: int)`: truyền 0..86399 giây để kiểm thử/tích hợp; `-1` trả về nguồn giờ thiết bị. Devkit chạy giờ mô phỏng, không xác nhận RTC/NTP phần cứng.



## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #15151d"></div>
<div rect="10,8,26,2" style="background: #a695d2"></div>
<div rect="156,8,26,2" style="background: #a695d2"></div>
<div rect="39,3,114,13"><text style="font-family: pixel8; text-align: center; color: #a695d2">ARCH / RULE</text></div>
<div rect="8,16,176,28"><text id="mainclock" max="12" style="font-family: pixel16; text-align: center; color: #efe1f2">--:--</text></div>
<div rect="10,47,172,13"><text id="underclock" max="32" style="font-family: pixel8; text-align: center; color: #a695d2">CHUA CO GIO</text></div>
</scene>
<script>
import { s3c_rule_compact_setup, s3c_rule_compact_tick } from "clock/s3c-rule-compact";
function init() { s3c_rule_compact_setup(#mainclock, #underclock); }
function update(dt: time) { s3c_rule_compact_tick(); }
</script>
```

Cảnh chuẩn 192×64: `packages/TESTS/scenes/clock-s3c-rule-compact.dom`. Ảnh xem trước chụp từ runtime devkit; không phải ảnh chụp tấm LED.
