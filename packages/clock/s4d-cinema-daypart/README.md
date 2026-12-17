# clock/s4d-cinema-daypart 0.1.0

Dùng giờ địa phương phân loại khung sáng, matinee, buổi tối và qua đêm. Dòng mô tả là quy ước của gói, không phải lịch suất.

## API

- `s4d_cinema_daypart_setup(mainText: el, auxText: el)`
- `s4d_cinema_daypart_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s4d_cinema_daypart_setup, s4d_cinema_daypart_tick } from "clock/s4d-cinema-daypart";
function init() { s4d_cinema_daypart_setup(#readout, #subline); }
function update(dt: time) { s4d_cinema_daypart_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-cinema-daypart.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
