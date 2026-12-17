# clock/s3d-decimal-quanta 0.1.0

Bộ đếm phụ chuyển thời gian trôi qua hôm nay thành phần mười nghìn của ngày. Dòng chính vẫn là giờ/phút/giây chuẩn.

## API

- `s3d_decimal_quanta_setup(mainText: el, auxText: el)`
- `s3d_decimal_quanta_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s3d_decimal_quanta_setup, s3d_decimal_quanta_tick } from "clock/s3d-decimal-quanta";
function init() { s3d_decimal_quanta_setup(#readout, #subline); }
function update(dt: time) { s3d_decimal_quanta_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s3d-decimal-quanta.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
