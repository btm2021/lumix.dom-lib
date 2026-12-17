# clock/s3d-relay-panel 0.1.0

Mặt relay hai dòng: giờ địa phương 24h có giây, dưới là kênh quý giờ 1–4 của giờ hiện tại. Đọc trực tiếp từ clock firmware.

## API

- `s3d_relay_panel_setup(mainText: el, auxText: el)`
- `s3d_relay_panel_tick()`



## Cách ghép vào cảnh

```html
<script>
import { s3d_relay_panel_setup, s3d_relay_panel_tick } from "clock/s3d-relay-panel";
function init() { s3d_relay_panel_setup(#readout, #subline); }
function update(dt: time) { s3d_relay_panel_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s3d-relay-panel.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
