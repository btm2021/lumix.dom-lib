# typo/pendulum 0.1.0

Tiêu đề treo như quả lắc: nhanh nhất ở giữa, chậm lại khi lên cao ở hai bên. Toàn bộ chữ giữ nguyên khoảng cách, không nghiêng nét.

## API

- `pendulum_add(e: el)`
- `pendulum_setup(periodIn: time, distanceIn: int)`
- `pendulum_step(dt: time)`

Trong `init()`, gọi `pendulum_add` theo thứ tự đọc rồi `pendulum_setup`. Trong `update(dt)`, gọi `pendulum_step(dt)` một lần mỗi khung. Một hộp chữ là đủ. Chừa hai bên ít nhất 70% và phía trên 30% chiều dài dây ảo. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `y`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `6200` | 3500–16000 | Chu kỳ (ms) |
| `distance` | `32` | 10–45 | Chiều dài dây ảo (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #160e15"></div>
<div id="rl" rect="7,52,24,1" style="background: #b19bf3"></div>
<div id="rr" rect="161,52,24,1" style="background: #b19bf3"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #b19bf3">Cửa hàng đồng hồ</text></div>
<div rect="4,18,184,26"><text id="w0" style="font-family: pixel16; text-align: center; color: #ffcc65">TÍCH TẮC</text></div>
</scene>
<script seed="37">
import { pendulum_add, pendulum_setup, pendulum_step } from "typo/pendulum";
function init() {
  pendulum_add(#w0);
  pendulum_setup(6200ms, 32);
}
function update(dt: time) {
  pendulum_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-pendulum.dom](../../TESTS/scenes/typo-pendulum.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/pendulum`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
