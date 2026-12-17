# clock/s4d-projection-frame-estimate 0.1.0

Ước số khung chiếu ở chuẩn danh nghĩa 24 khung mỗi giây, chỉ tăng theo giây đồng hồ; không phải timecode đồng bộ khung phim.

## API

- `s4d_projection_frame_estimate_setup(mainText: el, auxText: el)`
- `s4d_projection_frame_estimate_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s4d_projection_frame_estimate_setup, s4d_projection_frame_estimate_tick } from "clock/s4d-projection-frame-estimate";
function init() { s4d_projection_frame_estimate_setup(#readout, #subline); }
function update(dt: time) { s4d_projection_frame_estimate_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-projection-frame-estimate.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
