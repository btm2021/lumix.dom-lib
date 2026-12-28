# clock/s3a-station-seconds 0.1.0

Giờ/phút ở chính giữa, dòng giây riêng giúp người đứng xa thấy hệ thống còn cập nhật.

## API

- `s3a_station_seconds_setup(mainv0: el, auxv0: el)`: hai phần tử chữ (chừa đủ chỗ cho giá trị dài nhất).
- `s3a_station_seconds_tick()`: đọc giây từ giờ địa phương của card qua sys/util, chỉ ghi lại khi giây đổi. Khi không có giờ hiển thị `--:--` và dấu chờ ở dòng phụ.

Devkit chạy thời gian giả lập bắt đầu 08:00:00, rồi tăng theo thời gian mô phỏng. Ảnh bìa không phải giờ thực trên thiết bị.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #04111d"></div>
<div rect="7,5,178,54" style="background: #053139"></div>
<div rect="10,8,29,2" style="background: #74b4b6"></div>
<div rect="153,53,29,2" style="background: #74b4b6"></div>
<div rect="120,19,55,37" style="background: #04111d"></div>
<div rect="8,8,176,13"><text style="font-family: pixel8; text-align: center; color: #74b4b6">GIỜ GA</text></div>
<div rect="9,23,116,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #c5faff">00:00</text></div>
<div rect="126,27,58,13"><text id="aux" style="font-family: pixel8; text-align: center; color: #74b4b6">00 GIÂY</text></div>
</scene>
<script>
import { s3a_station_seconds_setup, s3a_station_seconds_tick } from "clock/s3a-station-seconds";
function init() { s3a_station_seconds_setup(#readout, #aux); }
function update(dt: time) { s3a_station_seconds_tick(); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/clock-s3a-station-seconds.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
