# clock/s3d-minute-remainder 0.1.0

Số giây còn lại đến đầu phút kế tiếp là số lớn. Dòng dưới ghi rõ giờ địa phương hiện tại, không phải đồng hồ bấm giờ.

## API

- `s3d_minute_remainder_setup(mainText: el, auxText: el)`
- `s3d_minute_remainder_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s3d_minute_remainder_setup, s3d_minute_remainder_tick } from "clock/s3d-minute-remainder";
function init() { s3d_minute_remainder_setup(#readout, #subline); }
function update(dt: time) { s3d_minute_remainder_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s3d-minute-remainder.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
