# clock/s4d-open-timer 0.1.0

Bộ đếm giờ đã mở cửa, chạy từ 08:00 đến 17:00 và đứng yên ngoài khung. Dòng dưới báo trạng thái hiện tại.

## API

- `s4d_open_timer_setup(mainText: el, auxText: el)`
- `s4d_open_timer_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s4d_open_timer_setup, s4d_open_timer_tick } from "clock/s4d-open-timer";
function init() { s4d_open_timer_setup(#readout, #subline); }
function update(dt: time) { s4d_open_timer_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-open-timer.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
