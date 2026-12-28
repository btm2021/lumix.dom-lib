# clock/s3a-lane-clock 0.1.0

Giờ địa phương đủ giây, dấu điểm làn đổi nhịp theo giây chẵn/lẻ để nhìn được ở bảng dài.

## API

- `s3a_lane_clock_setup(mainv0: el, auxv0: el)`: hai phần tử chữ (chừa đủ chỗ cho giá trị dài nhất).
- `s3a_lane_clock_tick()`: đọc giây từ giờ địa phương của card qua sys/util, chỉ ghi lại khi giây đổi. Khi không có giờ hiển thị `--:--` và dấu chờ ở dòng phụ.

Devkit chạy thời gian giả lập bắt đầu 08:00:00, rồi tăng theo thời gian mô phỏng. Ảnh bìa không phải giờ thực trên thiết bị.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #071329"></div>
<div rect="7,5,178,54" style="background: #403021"></div>
<div rect="10,8,29,2" style="background: #dea666"></div>
<div rect="153,53,29,2" style="background: #dea666"></div>
<div rect="58,44,77,13" style="background: #071329"></div>
<div rect="5,6,182,13"><text style="font-family: pixel8; text-align: center; color: #dea666">GIỜ ĐỊA PHƯƠNG</text></div>
<div rect="2,19,188,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #ffe1a1">00:00:00</text></div>
<div rect="61,45,70,15"><text id="aux" style="font-family: pixel8; text-align: center; color: #dea666">LAN A ></text></div>
</scene>
<script>
import { s3a_lane_clock_setup, s3a_lane_clock_tick } from "clock/s3a-lane-clock";
function init() { s3a_lane_clock_setup(#readout, #aux); }
function update(dt: time) { s3a_lane_clock_tick(); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/clock-s3a-lane-clock.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
