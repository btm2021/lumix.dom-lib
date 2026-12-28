# typo/s3a-twin-arrival 0.1.0

Hai tín hiệu bật từ mép và tiến vào trung tâm; vạch sáng nhanh nhất chỉ bắc một đến hai chữ.

## API

- `s3a_twin_arrival_add(e: el)`: đăng ký tối đa 20 phần tử chữ theo thứ tự đọc; mỗi chữ phải có vùng di chuyển riêng.
- `s3a_twin_arrival_setup(base: color, accent: color, period: time)` và `s3a_twin_arrival_step(dt: time)`.

Không cùng lúc dùng track CSS để điều khiển x, y, alpha hoặc color của một phần tử do gói đang chạy.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #08121c"></div>
<div rect="14,48,15,2" style="background: #7dc6a4"></div>
<div rect="163,48,15,2" style="background: #7dc6a4"></div>
<div rect="4,45,184,13"><text style="font-family: pixel8; text-align: center; color: #7dc6a4">SÂN GA 03</text></div>
<div rect="29,15,19,26"><text id="g0" style="font-family: pixel16; color: #7dc6a4; text-align: center">T</text></div>
<div rect="48,15,19,26"><text id="g1" style="font-family: pixel16; color: #7dc6a4; text-align: center">À</text></div>
<div rect="67,15,19,26"><text id="g2" style="font-family: pixel16; color: #7dc6a4; text-align: center">U</text></div>
<div rect="105,15,19,26"><text id="g3" style="font-family: pixel16; color: #7dc6a4; text-align: center">Đ</text></div>
<div rect="124,15,19,26"><text id="g4" style="font-family: pixel16; color: #7dc6a4; text-align: center">Ế</text></div>
<div rect="143,15,19,26"><text id="g5" style="font-family: pixel16; color: #7dc6a4; text-align: center">N</text></div>
</scene>
<script>
import { s3a_twin_arrival_add, s3a_twin_arrival_setup, s3a_twin_arrival_step } from "typo/s3a-twin-arrival";
function init() {
  s3a_twin_arrival_add(#g0);
  s3a_twin_arrival_add(#g1);
  s3a_twin_arrival_add(#g2);
  s3a_twin_arrival_add(#g3);
  s3a_twin_arrival_add(#g4);
  s3a_twin_arrival_add(#g5);
  s3a_twin_arrival_setup(#7dc6a4, #caf5df, 8900ms);
}
function update(dt: time) { s3a_twin_arrival_step(dt); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/typo-s3a-twin-arrival.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
