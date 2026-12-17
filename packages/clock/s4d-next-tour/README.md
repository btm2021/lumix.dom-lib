# clock/s4d-next-tour 0.1.0

Suất thuyết minh lặp từ mốc 00:15, bước thiết lập được. Sau suất cuối, đồng hồ tính đích vào ngày hôm sau.

## API

- `s4d_next_tour_setup(mainText: el, auxText: el, inputValue: int)`
- `s4d_next_tour_tick()`

- Khoảng tour (phút): mặc định 75; 15…90.

## Cách ghép vào cảnh

```html
<script>
import { s4d_next_tour_setup, s4d_next_tour_tick } from "clock/s4d-next-tour";
function init() { s4d_next_tour_setup(#readout, #subline, 75); }
function update(dt: time) { s4d_next_tour_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-next-tour.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
