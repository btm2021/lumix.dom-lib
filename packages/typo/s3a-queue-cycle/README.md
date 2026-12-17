# typo/s3a-queue-cycle 0.1.0

Từng chữ nâng lên đúng lượt như gọi người lên thang; hàng đợi vẫn hiện để xem kịp.

## API

- `s3a_queue_cycle_add(e: el)`: đăng ký tối đa 20 phần tử chữ theo thứ tự đọc; mỗi chữ phải có vùng di chuyển riêng.
- `s3a_queue_cycle_setup(base: color, accent: color, period: time)` và `s3a_queue_cycle_step(dt: time)`.

Không cùng lúc dùng track CSS để điều khiển x, y, alpha hoặc color của một phần tử do gói đang chạy.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #10160b"></div>
<div rect="14,48,15,2" style="background: #74bcc5"></div>
<div rect="163,48,15,2" style="background: #74bcc5"></div>
<div rect="4,45,184,13"><text style="font-family: pixel8; text-align: center; color: #74bcc5">GỌI LƯỢT TIẾP</text></div>
<div rect="28,15,17,26"><text id="g0" style="font-family: pixel16; color: #74bcc5; text-align: center">X</text></div>
<div rect="45,15,17,26"><text id="g1" style="font-family: pixel16; color: #74bcc5; text-align: center">Ế</text></div>
<div rect="62,15,17,26"><text id="g2" style="font-family: pixel16; color: #74bcc5; text-align: center">P</text></div>
<div rect="96,15,17,26"><text id="g3" style="font-family: pixel16; color: #74bcc5; text-align: center">H</text></div>
<div rect="113,15,17,26"><text id="g4" style="font-family: pixel16; color: #74bcc5; text-align: center">À</text></div>
<div rect="130,15,17,26"><text id="g5" style="font-family: pixel16; color: #74bcc5; text-align: center">N</text></div>
<div rect="147,15,17,26"><text id="g6" style="font-family: pixel16; color: #74bcc5; text-align: center">G</text></div>
</scene>
<script>
import { s3a_queue_cycle_add, s3a_queue_cycle_setup, s3a_queue_cycle_step } from "typo/s3a-queue-cycle";
function init() {
  s3a_queue_cycle_add(#g0);
  s3a_queue_cycle_add(#g1);
  s3a_queue_cycle_add(#g2);
  s3a_queue_cycle_add(#g3);
  s3a_queue_cycle_add(#g4);
  s3a_queue_cycle_add(#g5);
  s3a_queue_cycle_add(#g6);
  s3a_queue_cycle_setup(#74bcc5, #d2ffff, 9300ms);
}
function update(dt: time) { s3a_queue_cycle_step(dt); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/typo-s3a-queue-cycle.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.
