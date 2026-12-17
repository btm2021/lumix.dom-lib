# clock/s4d-exhibit-age 0.1.0

Đếm số ngày lịch đã trôi qua từ ngày mở triển lãm nhập dạng YYYYMMDD. Báo ngày chưa tới hoặc ngày không hợp lệ rõ ràng.

## API

- `s4d_exhibit_age_setup(mainText: el, auxText: el, inputValue: int)`
- `s4d_exhibit_age_tick()`

- Ngày mở YYYYMMDD: mặc định 20261201; 20000101…20991231.

## Cách ghép vào cảnh

```html
<script>
import { s4d_exhibit_age_setup, s4d_exhibit_age_tick } from "clock/s4d-exhibit-age";
function init() { s4d_exhibit_age_setup(#readout, #subline, 20261201); }
function update(dt: time) { s4d_exhibit_age_tick(); }
</script>
```

## Kiểm trên card

Đọc giây kể từ 00:00 địa phương qua sys/util.clock() và chỉ cập nhật khi giây đổi. Nếu firmware trả giá trị âm, hiện dấu gạch và CHUA CO GIO. Preview dùng đồng hồ giả lập deterministic của devkit, không xác nhận RTC, NTP hoặc múi giờ trên board vật lý.

Cảnh thử: `packages/TESTS/scenes/clock-s4d-exhibit-age.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
