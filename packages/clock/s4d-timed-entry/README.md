# clock/s4d-timed-entry 0.1.0

Đồng hồ tìm lượt vào cửa kế tiếp theo bước phút cấu hình. Gần cuối ngày, lượt sau được chặn ở đúng 00:00.

## API

- `s4d_timed_entry_setup(mainText: el, auxText: el, inputValue: int)`
- `s4d_timed_entry_tick()`

- Khoảng lượt (phút): mặc định 20; 5…45.

## Cách ghép vào cảnh

```html
<script>
import { s4d_timed_entry_setup, s4d_timed_entry_tick } from "clock/s4d-timed-entry";
function init() { s4d_timed_entry_setup(#readout, #subline, 20); }
function update(dt: time) { s4d_timed_entry_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-timed-entry.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
