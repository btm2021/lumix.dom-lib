# clock/s3a-midnight-remaining 0.1.0

Dòng chính là giờ card; dòng phụ đếm đến nửa đêm tiếp theo theo giây của đồng hồ địa phương.

## API

- `s3a_midnight_remaining_setup(mainv0: el, auxv0: el)`: hai phần tử chữ (chừa đủ chỗ cho giá trị dài nhất).
- `s3a_midnight_remaining_tick()`: đọc giây từ giờ địa phương của card qua sys/util, chỉ ghi lại khi giây đổi. Khi không có giờ hiển thị `--:--` và dấu chờ ở dòng phụ.

Devkit chạy thời gian giả lập bắt đầu 08:00:00, rồi tăng theo thời gian mô phỏng. Ảnh bìa không phải giờ thực trên thiết bị.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #10160b"></div>
<div rect="7,5,178,54" style="background: #2d1c36"></div>
<div rect="10,8,29,2" style="background: #ac94cc"></div>
<div rect="153,53,29,2" style="background: #ac94cc"></div>
<div rect="8,44,176,13" style="background: #10160b"></div>
<div rect="5,6,182,13"><text style="font-family: pixel8; text-align: center; color: #ac94cc">CUỐI NGÀY</text></div>
<div rect="13,17,166,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #eed4fa">00:00</text></div>
<div rect="8,44,176,13"><text id="aux" style="font-family: pixel8; text-align: center; color: #ac94cc">CON 00:00:00</text></div>
</scene>
<script>
import { s3a_midnight_remaining_setup, s3a_midnight_remaining_tick } from "clock/s3a-midnight-remaining";
function init() { s3a_midnight_remaining_setup(#readout, #aux); }
function update(dt: time) { s3a_midnight_remaining_tick(); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/clock-s3a-midnight-remaining.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
