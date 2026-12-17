# typo/motion-trail 0.1.0

Tiêu đề tăng tốc rồi phanh ở hai đầu. Ba bóng chữ nối nhau theo đúng đường đi với độ trễ khác nhau và độ sáng giảm dần.

## API

- `motiontrail_add(e: el)`
- `motiontrail_setup(periodIn: time, distanceIn: int)`
- `motiontrail_step(dt: time)`

Trong `init()`, gọi `motiontrail_add` theo thứ tự đọc rồi `motiontrail_setup`. Trong `update(dt)`, gọi `motiontrail_step(dt)` một lần mỗi khung. Mỗi nhóm gồm bốn hộp chữ trùng vị trí, lần lượt từ bóng xa nhất đến mặt chữ. Chừa `distance` ở cả hai bên. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `alpha`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `4600` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `25` | 5–42 | Quãng trượt mỗi bên (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #06162b"></div>
<div id="rl" rect="7,52,13,1" style="background: #75cdff"></div>
<div id="rr" rect="172,52,13,1" style="background: #75cdff"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #75cdff">Giao hàng nội thành</text></div>
<div rect="4,13,184,26"><text id="w0" style="font-family: pixel16; text-align: center; color: #6ca9ff">TỐC ĐỘ</text></div>
<div rect="4,13,184,26"><text id="w1" style="font-family: pixel16; text-align: center; color: #5cb5ff">TỐC ĐỘ</text></div>
<div rect="4,13,184,26"><text id="w2" style="font-family: pixel16; text-align: center; color: #35d5ff">TỐC ĐỘ</text></div>
<div rect="4,13,184,26"><text id="w3" style="font-family: pixel16; text-align: center; color: #fffcd4">TỐC ĐỘ</text></div>
</scene>
<script seed="37">
import { motiontrail_add, motiontrail_setup, motiontrail_step } from "typo/motion-trail";
function init() {
  motiontrail_add(#w0);
  motiontrail_add(#w1);
  motiontrail_add(#w2);
  motiontrail_add(#w3);
  motiontrail_setup(4600ms, 25);
}
function update(dt: time) {
  motiontrail_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-motion-trail.dom](../../TESTS/scenes/typo-motion-trail.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/motion-trail`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
