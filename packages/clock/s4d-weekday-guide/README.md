# clock/s4d-weekday-guide 0.1.0

Dòng dưới là thứ theo đồng hồ hệ thống. Không suy ra thứ từ múi giờ trình duyệt và không giả dữ liệu lịch.

## API

- `s4d_weekday_guide_setup(mainText: el, auxText: el)`
- `s4d_weekday_guide_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s4d_weekday_guide_setup, s4d_weekday_guide_tick } from "clock/s4d-weekday-guide";
function init() { s4d_weekday_guide_setup(#readout, #subline); }
function update(dt: time) { s4d_weekday_guide_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-weekday-guide.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
