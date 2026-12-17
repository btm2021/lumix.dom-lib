# typo/s3a-platform-switch 0.1.0

Hai nửa số tuyến lên màu theo hai pha; một nửa gần tiến, nửa còn lại lùi nhẹ. Đọc được cả hai nhánh.

## API

- `s3a_platform_switch_add(e: el)`: đăng ký tối đa 20 phần tử chữ theo thứ tự đọc; mỗi chữ phải có vùng di chuyển riêng.
- `s3a_platform_switch_setup(base: color, accent: color, period: time)` và `s3a_platform_switch_step(dt: time)`.

Không cùng lúc dùng track CSS để điều khiển x, y, alpha hoặc color của một phần tử do gói đang chạy.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #130d1d"></div>
<div rect="14,48,15,2" style="background: #a78ecd"></div>
<div rect="163,48,15,2" style="background: #a78ecd"></div>
<div rect="4,45,184,13"><text style="font-family: pixel8; text-align: center; color: #a78ecd">ĐỔI TUYẾN</text></div>
<div rect="48,15,19,26"><text id="g0" style="font-family: pixel16; color: #a78ecd; text-align: center">A</text></div>
<div rect="67,15,19,26"><text id="g1" style="font-family: pixel16; color: #a78ecd; text-align: center">1</text></div>
<div rect="105,15,19,26"><text id="g2" style="font-family: pixel16; color: #a78ecd; text-align: center">B</text></div>
<div rect="124,15,19,26"><text id="g3" style="font-family: pixel16; color: #a78ecd; text-align: center">4</text></div>
</scene>
<script>
import { s3a_platform_switch_add, s3a_platform_switch_setup, s3a_platform_switch_step } from "typo/s3a-platform-switch";
function init() {
  s3a_platform_switch_add(#g0);
  s3a_platform_switch_add(#g1);
  s3a_platform_switch_add(#g2);
  s3a_platform_switch_add(#g3);
  s3a_platform_switch_setup(#a78ecd, #dfceff, 8500ms);
}
function update(dt: time) { s3a_platform_switch_step(dt); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/typo-s3a-platform-switch.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
