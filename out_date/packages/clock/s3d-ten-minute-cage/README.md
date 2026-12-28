# clock/s3d-ten-minute-cage 0.1.0

Hiện giờ địa phương và số ô 10 phút trong ngày, đếm từ 000 đến 143. Ô không thay thế giờ; chỉ biểu diễn vị trí trong ngày.

## API

- `s3d_ten_minute_cage_setup(mainText: el, auxText: el)`
- `s3d_ten_minute_cage_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s3d_ten_minute_cage_setup, s3d_ten_minute_cage_tick } from "clock/s3d-ten-minute-cage";
function init() { s3d_ten_minute_cage_setup(#readout, #subline); }
function update(dt: time) { s3d_ten_minute_cage_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s3d-ten-minute-cage.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
