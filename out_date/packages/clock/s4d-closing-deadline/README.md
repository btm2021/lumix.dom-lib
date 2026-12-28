# clock/s4d-closing-deadline 0.1.0

Hiện thời gian tới 18:00 ngày kết thúc cấu hình, tách số ngày và giờ còn lại để tránh tràn số. Dùng ngày lịch thiết bị.

## API

- `s4d_closing_deadline_setup(mainText: el, auxText: el, inputValue: int)`
- `s4d_closing_deadline_tick()`

- Ngày đóng YYYYMMDD: mặc định 20261231; 20000101…20991231.

## Cách ghép vào cảnh

```html
<script>
import { s4d_closing_deadline_setup, s4d_closing_deadline_tick } from "clock/s4d-closing-deadline";
function init() { s4d_closing_deadline_setup(#readout, #subline, 20261231); }
function update(dt: time) { s4d_closing_deadline_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-closing-deadline.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
