# clock/s3d-shift-epoch 0.1.0

Mặt chính cho số giờ, phút, giây kể từ lần gần nhất đến giờ vào ca đã đặt. Trước giờ vào ca, phần chênh thuộc ca ngày trước.

## API

- `s3d_shift_epoch_setup(mainText: el, auxText: el, hourIn: int)`
- `s3d_shift_epoch_tick()`

- Giờ vào ca: mặc định 6; 0…23.

## Cách ghép vào cảnh

```html
<script>
import { s3d_shift_epoch_setup, s3d_shift_epoch_tick } from "clock/s3d-shift-epoch";
function init() { s3d_shift_epoch_setup(#readout, #subline, 6); }
function update(dt: time) { s3d_shift_epoch_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s3d-shift-epoch.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
