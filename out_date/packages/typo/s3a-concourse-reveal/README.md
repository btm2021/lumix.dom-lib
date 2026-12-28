# typo/s3a-concourse-reveal 0.1.0

Hai nửa dòng tiến vào từ hai chiều dọc. Chữ nửa trái đi lên, chữ nửa phải đi xuống theo nhịp từng trạm.

## API

- `s3a_concourse_reveal_add(e: el)`: đăng ký tối đa 20 phần tử chữ theo thứ tự đọc; mỗi chữ phải có vùng di chuyển riêng.
- `s3a_concourse_reveal_setup(base: color, accent: color, period: time)` và `s3a_concourse_reveal_step(dt: time)`.

Không cùng lúc dùng track CSS để điều khiển x, y, alpha hoặc color của một phần tử do gói đang chạy.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #04111d"></div>
<div rect="14,48,15,2" style="background: #74bcc5"></div>
<div rect="163,48,15,2" style="background: #74bcc5"></div>
<div rect="4,45,184,13"><text style="font-family: pixel8; text-align: center; color: #74bcc5">ĐƯỜNG VÀO KHU CHỜ</text></div>
<div rect="39,15,19,26"><text id="g0" style="font-family: pixel16; color: #74bcc5; text-align: center">G</text></div>
<div rect="58,15,19,26"><text id="g1" style="font-family: pixel16; color: #74bcc5; text-align: center">A</text></div>
<div rect="96,15,19,26"><text id="g2" style="font-family: pixel16; color: #74bcc5; text-align: center">Đ</text></div>
<div rect="115,15,19,26"><text id="g3" style="font-family: pixel16; color: #74bcc5; text-align: center">Ế</text></div>
<div rect="134,15,19,26"><text id="g4" style="font-family: pixel16; color: #74bcc5; text-align: center">N</text></div>
</scene>
<script>
import { s3a_concourse_reveal_add, s3a_concourse_reveal_setup, s3a_concourse_reveal_step } from "typo/s3a-concourse-reveal";
function init() {
  s3a_concourse_reveal_add(#g0);
  s3a_concourse_reveal_add(#g1);
  s3a_concourse_reveal_add(#g2);
  s3a_concourse_reveal_add(#g3);
  s3a_concourse_reveal_add(#g4);
  s3a_concourse_reveal_setup(#74bcc5, #d2ffff, 7200ms);
}
function update(dt: time) { s3a_concourse_reveal_step(dt); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/typo-s3a-concourse-reveal.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
