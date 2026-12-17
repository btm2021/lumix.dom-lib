# clock/s4d-to-midnight 0.1.0

Đếm khoảng thời gian đến 00:00 ngày kế tiếp. Khi đang 00:00, thời gian còn một ngày tròn, không nhảy về 00:00:00.

## API

- `s4d_to_midnight_setup(mainText: el, auxText: el)`
- `s4d_to_midnight_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s4d_to_midnight_setup, s4d_to_midnight_tick } from "clock/s4d-to-midnight";
function init() { s4d_to_midnight_setup(#readout, #subline); }
function update(dt: time) { s4d_to_midnight_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-to-midnight.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
