# clock/s4d-calendar-ordinal 0.1.0

Hiện ngày thứ bao nhiêu trong năm. Bộ tính tính đúng năm nhuận, kiểm ngày của tháng và báo rõ nếu dữ liệu ngày không hợp lệ.

## API

- `s4d_calendar_ordinal_setup(mainText: el, auxText: el)`
- `s4d_calendar_ordinal_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s4d_calendar_ordinal_setup, s4d_calendar_ordinal_tick } from "clock/s4d-calendar-ordinal";
function init() { s4d_calendar_ordinal_setup(#readout, #subline); }
function update(dt: time) { s4d_calendar_ordinal_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-calendar-ordinal.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
