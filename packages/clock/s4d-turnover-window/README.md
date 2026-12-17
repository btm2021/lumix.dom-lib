# clock/s4d-turnover-window 0.1.0

Chỉ ra lúc chuẩn bị đổi phiên: bốn phút cuối mỗi khối nửa giờ chuyển sang trạng thái dọn phòng, sau đó bắt đầu lại.

## API

- `s4d_turnover_window_setup(mainText: el, auxText: el)`
- `s4d_turnover_window_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s4d_turnover_window_setup, s4d_turnover_window_tick } from "clock/s4d-turnover-window";
function init() { s4d_turnover_window_setup(#readout, #subline); }
function update(dt: time) { s4d_turnover_window_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-turnover-window.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
