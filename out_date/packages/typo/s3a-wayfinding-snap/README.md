# typo/s3a-wayfinding-snap 0.1.0

Chữ nảy một lần qua vạch chuẩn sau đó trở về, các chữ nhỏ vẫn tách nhau.

## API

- `s3a_wayfinding_snap_add(e: el)`: đăng ký tối đa 20 phần tử chữ theo thứ tự đọc; mỗi chữ phải có vùng di chuyển riêng.
- `s3a_wayfinding_snap_setup(base: color, accent: color, period: time)` và `s3a_wayfinding_snap_step(dt: time)`.

Không cùng lúc dùng track CSS để điều khiển x, y, alpha hoặc color của một phần tử do gói đang chạy.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #08151a"></div>
<div rect="14,48,15,2" style="background: #7dc6a4"></div>
<div rect="163,48,15,2" style="background: #7dc6a4"></div>
<div rect="4,45,184,13"><text style="font-family: pixel8; text-align: center; color: #7dc6a4">HƯỚNG CỬA SỐ 2</text></div>
<div rect="29,15,19,26"><text id="g0" style="font-family: pixel16; color: #7dc6a4; text-align: center">R</text></div>
<div rect="48,15,19,26"><text id="g1" style="font-family: pixel16; color: #7dc6a4; text-align: center">Ẽ</text></div>
<div rect="86,15,19,26"><text id="g2" style="font-family: pixel16; color: #7dc6a4; text-align: center">P</text></div>
<div rect="105,15,19,26"><text id="g3" style="font-family: pixel16; color: #7dc6a4; text-align: center">H</text></div>
<div rect="124,15,19,26"><text id="g4" style="font-family: pixel16; color: #7dc6a4; text-align: center">Ả</text></div>
<div rect="143,15,19,26"><text id="g5" style="font-family: pixel16; color: #7dc6a4; text-align: center">I</text></div>
</scene>
<script>
import { s3a_wayfinding_snap_add, s3a_wayfinding_snap_setup, s3a_wayfinding_snap_step } from "typo/s3a-wayfinding-snap";
function init() {
  s3a_wayfinding_snap_add(#g0);
  s3a_wayfinding_snap_add(#g1);
  s3a_wayfinding_snap_add(#g2);
  s3a_wayfinding_snap_add(#g3);
  s3a_wayfinding_snap_add(#g4);
  s3a_wayfinding_snap_add(#g5);
  s3a_wayfinding_snap_setup(#7dc6a4, #caf5df, 7000ms);
}
function update(dt: time) { s3a_wayfinding_snap_step(dt); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/typo-s3a-wayfinding-snap.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
