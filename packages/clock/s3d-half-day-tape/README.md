# clock/s3d-half-day-tape 0.1.0

Đồng hồ 12 giờ có chỉ thị AM/PM ở dòng phụ. Giờ 0 và 12 đều ghi 12, giữ cú pháp người dùng quen thấy.

## API

- `s3d_half_day_tape_setup(mainText: el, auxText: el)`
- `s3d_half_day_tape_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s3d_half_day_tape_setup, s3d_half_day_tape_tick } from "clock/s3d-half-day-tape";
function init() { s3d_half_day_tape_setup(#readout, #subline); }
function update(dt: time) { s3d_half_day_tape_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s3d-half-day-tape.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
