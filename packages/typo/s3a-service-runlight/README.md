# typo/s3a-service-runlight 0.1.0

Dòng dịch vụ đổi cường độ theo hai nhóm chẵn/lẻ. Chữ đứng yên, chỉ thay độ nóng của đèn chữ.

## API

- `s3a_service_runlight_add(e: el)`: đăng ký tối đa 20 phần tử chữ theo thứ tự đọc; mỗi chữ phải có vùng di chuyển riêng.
- `s3a_service_runlight_setup(base: color, accent: color, period: time)` và `s3a_service_runlight_step(dt: time)`.

Không cùng lúc dùng track CSS để điều khiển x, y, alpha hoặc color của một phần tử do gói đang chạy.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #0d1420"></div>
<div rect="14,48,15,2" style="background: #a78ecd"></div>
<div rect="163,48,15,2" style="background: #a78ecd"></div>
<div rect="4,45,184,13"><text style="font-family: pixel8; text-align: center; color: #a78ecd">PHỤC VỤ TỚI 22:00</text></div>
<div rect="39,15,19,26"><text id="g0" style="font-family: pixel16; color: #a78ecd; text-align: center">M</text></div>
<div rect="58,15,19,26"><text id="g1" style="font-family: pixel16; color: #a78ecd; text-align: center">Ở</text></div>
<div rect="96,15,19,26"><text id="g2" style="font-family: pixel16; color: #a78ecd; text-align: center">C</text></div>
<div rect="115,15,19,26"><text id="g3" style="font-family: pixel16; color: #a78ecd; text-align: center">Ử</text></div>
<div rect="134,15,19,26"><text id="g4" style="font-family: pixel16; color: #a78ecd; text-align: center">A</text></div>
</scene>
<script>
import { s3a_service_runlight_add, s3a_service_runlight_setup, s3a_service_runlight_step } from "typo/s3a-service-runlight";
function init() {
  s3a_service_runlight_add(#g0);
  s3a_service_runlight_add(#g1);
  s3a_service_runlight_add(#g2);
  s3a_service_runlight_add(#g3);
  s3a_service_runlight_add(#g4);
  s3a_service_runlight_setup(#a78ecd, #dfceff, 6500ms);
}
function update(dt: time) { s3a_service_runlight_step(dt); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/typo-s3a-service-runlight.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
