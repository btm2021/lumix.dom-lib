# clock/s3a-day-turn 0.1.0

Một ngày chia sáu ca bốn giờ. Chỉ mục ca lấy từ giờ card; giây hiển thị bên cạnh để theo dõi.

## API

- `s3a_day_turn_setup(mainv0: el, auxv0: el)`: hai phần tử chữ (chừa đủ chỗ cho giá trị dài nhất).
- `s3a_day_turn_tick()`: đọc giây từ giờ địa phương của card qua sys/util, chỉ ghi lại khi giây đổi. Khi không có giờ hiển thị `--:--` và dấu chờ ở dòng phụ.

Devkit chạy thời gian giả lập bắt đầu 08:00:00, rồi tăng theo thời gian mô phỏng. Ảnh bìa không phải giờ thực trên thiết bị.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #08121c"></div>
<div rect="7,5,178,54" style="background: #302621"></div>
<div rect="10,8,29,2" style="background: #c8af81"></div>
<div rect="153,53,29,2" style="background: #c8af81"></div>
<div rect="107,20,74,28" style="background: #08121c"></div>
<div rect="7,7,178,13"><text style="font-family: pixel8; text-align: center; color: #c8af81">CA TRỰC</text></div>
<div rect="4,22,105,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #fff1b2">00:00</text></div>
<div rect="107,27,77,13"><text id="aux" style="font-family: pixel8; text-align: center; color: #c8af81">CA 1/6 00</text></div>
</scene>
<script>
import { s3a_day_turn_setup, s3a_day_turn_tick } from "clock/s3a-day-turn";
function init() { s3a_day_turn_setup(#readout, #aux); }
function update(dt: time) { s3a_day_turn_tick(); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/clock-s3a-day-turn.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
