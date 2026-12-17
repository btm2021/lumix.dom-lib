# clock/s3d-octal-register 0.1.0

Giờ và phút là thập phân. Cặp cuối của dòng chính là giây hệ bát phân, ghi rõ ở dòng phía dưới cùng giá trị thập phân để đối chiếu.

## API

- `s3d_octal_register_setup(mainText: el, auxText: el)`
- `s3d_octal_register_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s3d_octal_register_setup, s3d_octal_register_tick } from "clock/s3d-octal-register";
function init() { s3d_octal_register_setup(#readout, #subline); }
function update(dt: time) { s3d_octal_register_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s3d-octal-register.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
