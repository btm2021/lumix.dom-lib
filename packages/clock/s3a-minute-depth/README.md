# clock/s3a-minute-depth 0.1.0

Mỗi 10 giây thêm một điểm vào thanh giây; số bên cạnh giúp đọc giữa hai nấc.

## API

- `s3a_minute_depth_setup(mainv0: el, auxv0: el)`: hai phần tử chữ (chừa đủ chỗ cho giá trị dài nhất).
- `s3a_minute_depth_tick()`: đọc giây từ giờ địa phương của card qua sys/util, chỉ ghi lại khi giây đổi. Khi không có giờ hiển thị `--:--` và dấu chờ ở dòng phụ.

Devkit chạy thời gian giả lập bắt đầu 08:00:00, rồi tăng theo thời gian mô phỏng. Ảnh bìa không phải giờ thực trên thiết bị.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #200e20"></div>
<div rect="7,5,178,54" style="background: #133047"></div>
<div rect="10,8,29,2" style="background: #7eb2d5"></div>
<div rect="153,53,29,2" style="background: #7eb2d5"></div>
<div rect="40,45,112,13" style="background: #200e20"></div>
<div rect="5,6,182,13"><text style="font-family: pixel8; text-align: center; color: #7eb2d5">NHỊP MỘT PHÚT</text></div>
<div rect="12,19,168,26"><text id="readout" style="font-family: pixel16; text-align: center; color: #ccefff">00:00</text></div>
<div rect="38,46,116,13"><text id="aux" style="font-family: pixel8; text-align: center; color: #7eb2d5">###### 00</text></div>
</scene>
<script>
import { s3a_minute_depth_setup, s3a_minute_depth_tick } from "clock/s3a-minute-depth";
function init() { s3a_minute_depth_setup(#readout, #aux); }
function update(dt: time) { s3a_minute_depth_tick(); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/clock-s3a-minute-depth.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
