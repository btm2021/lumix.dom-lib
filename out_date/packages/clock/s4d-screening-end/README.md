# clock/s4d-screening-end 0.1.0

Đếm ngược thời lượng chiếu trong một suất bắt đầu lúc 08:00. Trước suất hiện lời chờ, sau suất hiện hết giờ.

## API

- `s4d_screening_end_setup(mainText: el, auxText: el, inputValue: int)`
- `s4d_screening_end_tick()`

- Thời lượng phim (phút): mặc định 92; 15…150.

## Cách ghép vào cảnh

```html
<script>
import { s4d_screening_end_setup, s4d_screening_end_tick } from "clock/s4d-screening-end";
function init() { s4d_screening_end_setup(#readout, #subline, 92); }
function update(dt: time) { s4d_screening_end_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-screening-end.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
