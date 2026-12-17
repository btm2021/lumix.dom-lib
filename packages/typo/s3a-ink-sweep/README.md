# typo/s3a-ink-sweep 0.1.0

Chữ theo nguồn quét như bản in điện tử: đèn mảnh chạy ngang, chữ sau đường quét sáng hơn chữ chưa qua.

## API

- `s3a_ink_sweep_add(e: el)`: đăng ký tối đa 20 phần tử chữ theo thứ tự đọc; mỗi chữ phải có vùng di chuyển riêng.
- `s3a_ink_sweep_setup(base: color, accent: color, period: time)` và `s3a_ink_sweep_step(dt: time)`.

Không cùng lúc dùng track CSS để điều khiển x, y, alpha hoặc color của một phần tử do gói đang chạy.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #071329"></div>
<div rect="14,48,15,2" style="background: #d9874e"></div>
<div rect="163,48,15,2" style="background: #d9874e"></div>
<div rect="4,45,184,13"><text style="font-family: pixel8; text-align: center; color: #d9874e">TRẠM DỮ LIỆU</text></div>
<div rect="48,15,19,26"><text id="g0" style="font-family: pixel16; color: #d9874e; text-align: center">I</text></div>
<div rect="67,15,19,26"><text id="g1" style="font-family: pixel16; color: #d9874e; text-align: center">N</text></div>
<div rect="105,15,19,26"><text id="g2" style="font-family: pixel16; color: #d9874e; text-align: center">V</text></div>
<div rect="124,15,19,26"><text id="g3" style="font-family: pixel16; color: #d9874e; text-align: center">É</text></div>
</scene>
<script>
import { s3a_ink_sweep_add, s3a_ink_sweep_setup, s3a_ink_sweep_step } from "typo/s3a-ink-sweep";
function init() {
  s3a_ink_sweep_add(#g0);
  s3a_ink_sweep_add(#g1);
  s3a_ink_sweep_add(#g2);
  s3a_ink_sweep_add(#g3);
  s3a_ink_sweep_setup(#d9874e, #ffd59a, 6800ms);
}
function update(dt: time) { s3a_ink_sweep_step(dt); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/typo-s3a-ink-sweep.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
