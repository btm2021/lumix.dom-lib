# typo/s3a-elevator-flaps 0.1.0

Các thẻ chữ có chiều về trục khác nhau. Cả dòng chỉ đạt vạch chuẩn ở giữa chu kỳ, không chớp tắt.

## API

- `s3a_elevator_flaps_add(e: el)`: đăng ký tối đa 20 phần tử chữ theo thứ tự đọc; mỗi chữ phải có vùng di chuyển riêng.
- `s3a_elevator_flaps_setup(base: color, accent: color, period: time)` và `s3a_elevator_flaps_step(dt: time)`.

Không cùng lúc dùng track CSS để điều khiển x, y, alpha hoặc color của một phần tử do gói đang chạy.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #200e20"></div>
<div rect="14,48,15,2" style="background: #d9874e"></div>
<div rect="163,48,15,2" style="background: #d9874e"></div>
<div rect="4,45,184,13"><text style="font-family: pixel8; text-align: center; color: #d9874e">THANG MÁY ĐANG MỞ</text></div>
<div rect="29,15,19,26"><text id="g0" style="font-family: pixel16; color: #d9874e; text-align: center">T</text></div>
<div rect="48,15,19,26"><text id="g1" style="font-family: pixel16; color: #d9874e; text-align: center">Ầ</text></div>
<div rect="67,15,19,26"><text id="g2" style="font-family: pixel16; color: #d9874e; text-align: center">N</text></div>
<div rect="86,15,19,26"><text id="g3" style="font-family: pixel16; color: #d9874e; text-align: center">G</text></div>
<div rect="124,15,19,26"><text id="g4" style="font-family: pixel16; color: #d9874e; text-align: center">0</text></div>
<div rect="143,15,19,26"><text id="g5" style="font-family: pixel16; color: #d9874e; text-align: center">8</text></div>
</scene>
<script>
import { s3a_elevator_flaps_add, s3a_elevator_flaps_setup, s3a_elevator_flaps_step } from "typo/s3a-elevator-flaps";
function init() {
  s3a_elevator_flaps_add(#g0);
  s3a_elevator_flaps_add(#g1);
  s3a_elevator_flaps_add(#g2);
  s3a_elevator_flaps_add(#g3);
  s3a_elevator_flaps_add(#g4);
  s3a_elevator_flaps_add(#g5);
  s3a_elevator_flaps_setup(#d9874e, #ffd59a, 8600ms);
}
function update(dt: time) { s3a_elevator_flaps_step(dt); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/typo-s3a-elevator-flaps.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
