# clock/s3d-quarter-tape 0.1.0

Dòng chính là giờ hiện tại. Dòng phụ hiển thị phút và giây còn lại tới mốc chia 15 phút kế tiếp.

## API

- `s3d_quarter_tape_setup(mainText: el, auxText: el)`
- `s3d_quarter_tape_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s3d_quarter_tape_setup, s3d_quarter_tape_tick } from "clock/s3d-quarter-tape";
function init() { s3d_quarter_tape_setup(#readout, #subline); }
function update(dt: time) { s3d_quarter_tape_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s3d-quarter-tape.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
