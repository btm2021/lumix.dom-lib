# clock/s4d-guide-expiry 0.1.0

Hiện giờ trả dự kiến nếu nhận hướng dẫn âm thanh ngay bây giờ. Có đánh dấu sang ngày sau khi cộng vượt nửa đêm.

## API

- `s4d_guide_expiry_setup(mainText: el, auxText: el, inputValue: int)`
- `s4d_guide_expiry_tick()`

- Thời lượng thuê (phút): mặc định 45; 5…180.

## Cách ghép vào cảnh

```html
<script>
import { s4d_guide_expiry_setup, s4d_guide_expiry_tick } from "clock/s4d-guide-expiry";
function init() { s4d_guide_expiry_setup(#readout, #subline, 45); }
function update(dt: time) { s4d_guide_expiry_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-guide-expiry.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
