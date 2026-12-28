# clock/s4d-gallery-hours 0.1.0

Đồng hồ giờ địa phương, theo giờ mở cấu hình và khung vận hành tám tiếng. Dòng phụ báo thời lượng tới lần đóng hoặc mở kế tiếp.

## API

- `s4d_gallery_hours_setup(mainText: el, auxText: el, inputValue: int)`
- `s4d_gallery_hours_tick()`

- Giờ mở cửa: mặc định 8; 0…23.

## Cách ghép vào cảnh

```html
<script>
import { s4d_gallery_hours_setup, s4d_gallery_hours_tick } from "clock/s4d-gallery-hours";
function init() { s4d_gallery_hours_setup(#readout, #subline, 8); }
function update(dt: time) { s4d_gallery_hours_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-gallery-hours.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
