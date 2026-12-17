# clock/s3d-punchcard-bits 0.1.0

Hai nhóm ba bit ở dòng phụ là mã nhị phân của giây hiện tại. Dòng chính là giờ địa phương thông thường để đối chiếu.

## API

- `s3d_punchcard_bits_setup(mainText: el, auxText: el)`
- `s3d_punchcard_bits_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s3d_punchcard_bits_setup, s3d_punchcard_bits_tick } from "clock/s3d-punchcard-bits";
function init() { s3d_punchcard_bits_setup(#readout, #subline); }
function update(dt: time) { s3d_punchcard_bits_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s3d-punchcard-bits.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
