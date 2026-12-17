# typo/s3a-lanes-align 0.1.0

Chữ phía trái đi xuống nhẹ, chữ phía phải đi lên, rồi hợp dòng và dừng ở tâm.

## API

- `s3a_lanes_align_add(e: el)`: đăng ký tối đa 20 phần tử chữ theo thứ tự đọc; mỗi chữ phải có vùng di chuyển riêng.
- `s3a_lanes_align_setup(base: color, accent: color, period: time)` và `s3a_lanes_align_step(dt: time)`.

Không cùng lúc dùng track CSS để điều khiển x, y, alpha hoặc color của một phần tử do gói đang chạy.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #190d16"></div>
<div rect="14,48,15,2" style="background: #b3aa77"></div>
<div rect="163,48,15,2" style="background: #b3aa77"></div>
<div rect="4,45,184,13"><text style="font-family: pixel8; text-align: center; color: #b3aa77">ĐI THEO VẠCH</text></div>
<div rect="29,15,19,26"><text id="g0" style="font-family: pixel16; color: #b3aa77; text-align: center">L</text></div>
<div rect="48,15,19,26"><text id="g1" style="font-family: pixel16; color: #b3aa77; text-align: center">Ố</text></div>
<div rect="67,15,19,26"><text id="g2" style="font-family: pixel16; color: #b3aa77; text-align: center">I</text></div>
<div rect="105,15,19,26"><text id="g3" style="font-family: pixel16; color: #b3aa77; text-align: center">V</text></div>
<div rect="124,15,19,26"><text id="g4" style="font-family: pixel16; color: #b3aa77; text-align: center">À</text></div>
<div rect="143,15,19,26"><text id="g5" style="font-family: pixel16; color: #b3aa77; text-align: center">O</text></div>
</scene>
<script>
import { s3a_lanes_align_add, s3a_lanes_align_setup, s3a_lanes_align_step } from "typo/s3a-lanes-align";
function init() {
  s3a_lanes_align_add(#g0);
  s3a_lanes_align_add(#g1);
  s3a_lanes_align_add(#g2);
  s3a_lanes_align_add(#g3);
  s3a_lanes_align_add(#g4);
  s3a_lanes_align_add(#g5);
  s3a_lanes_align_setup(#b3aa77, #fff2ad, 8500ms);
}
function update(dt: time) { s3a_lanes_align_step(dt); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/typo-s3a-lanes-align.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
