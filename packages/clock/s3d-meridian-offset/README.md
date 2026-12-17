# clock/s3d-meridian-offset 0.1.0

Dòng chính cộng độ lệch phút do người dùng đặt; dòng phụ giữ giờ của card. Đây là độ lệch cố định, không tự đổi giờ mùa hè.

## API

- `s3d_meridian_offset_setup(mainText: el, auxText: el, shiftIn: int)`
- `s3d_meridian_offset_tick()`

- Lệch phút: mặc định 90; -720…840.

## Cách ghép vào cảnh

```html
<script>
import { s3d_meridian_offset_setup, s3d_meridian_offset_tick } from "clock/s3d-meridian-offset";
function init() { s3d_meridian_offset_setup(#readout, #subline, 90); }
function update(dt: time) { s3d_meridian_offset_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s3d-meridian-offset.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
