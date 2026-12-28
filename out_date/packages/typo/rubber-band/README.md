# typo/rubber-band 0.1.0

Ký tự đầu tiên neo cố định. Phần còn lại bị kéo giãn về bên phải, thả ra rồi giảm dần độ rung như dây chun.

## API

- `rubberband_add(e: el)`
- `rubberband_setup(periodIn: time, distanceIn: int)`
- `rubberband_step(dt: time)`

Trong `init()`, gọi `rubberband_add` theo thứ tự đọc rồi `rubberband_setup`. Trong `update(dt)`, gọi `rubberband_step(dt)` một lần mỗi khung. Chừa `distance` bên phải và đặt chữ cách nhau ít nhất 4 px để không chạm khi thả. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `4600` | 3600–16000 | Chu kỳ (ms) |
| `distance` | `20` | 4–32 | Độ kéo tổng (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0a111e"></div>
<div id="rl" rect="7,52,24,1" style="background: #79b6ff"></div>
<div id="rr" rect="161,52,24,1" style="background: #79b6ff"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #79b6ff">Lớp thể thao nhí</text></div>
<div rect="29,14,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #a0f86b">B</text></div>
<div rect="46,14,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #a0f86b">Ậ</text></div>
<div rect="63,14,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #a0f86b">T</text></div>
<div rect="95,14,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #a0f86b">N</text></div>
<div rect="112,14,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #a0f86b">H</text></div>
<div rect="129,14,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #a0f86b">Ả</text></div>
<div rect="146,14,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #a0f86b">Y</text></div>
</scene>
<script seed="37">
import { rubberband_add, rubberband_setup, rubberband_step } from "typo/rubber-band";
function init() {
  rubberband_add(#l0);
  rubberband_add(#l1);
  rubberband_add(#l2);
  rubberband_add(#l3);
  rubberband_add(#l4);
  rubberband_add(#l5);
  rubberband_add(#l6);
  rubberband_setup(4600ms, 20);
}
function update(dt: time) {
  rubberband_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-rubber-band.dom](../../TESTS/scenes/typo-rubber-band.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/rubber-band`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
