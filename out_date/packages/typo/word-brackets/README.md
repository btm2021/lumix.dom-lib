# typo/word-brackets 0.1.0

Ngoặc vuông tiến vào hai bên tiêu đề, dừng ngang mép chữ rồi mở ra. Điểm khóa được nhấn bằng màu sáng hơn.

## API

- `wordbrackets_add(e: el)`
- `wordbrackets_setup(periodIn: time, distanceIn: int)`
- `wordbrackets_step(dt: time)`

Trong `init()`, gọi `wordbrackets_add` theo thứ tự đọc rồi `wordbrackets_setup`. Trong `update(dt)`, gọi `wordbrackets_step(dt)` một lần mỗi khung. Mỗi nhóm ba phần tử: dòng chữ, ngoặc trái, ngoặc phải. Đặt hai ngoặc ở vị trí mở. Giữ khoảng hở lớn hơn `distance` để không che chữ. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `alpha`, `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `4500` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `20` | 3–36 | Khoảng đóng (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #181619"></div>
<div id="rl" rect="7,52,27,1" style="background: #7bd0cb"></div>
<div id="rr" rect="158,52,27,1" style="background: #7bd0cb"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #7bd0cb">Áp dụng hôm nay</text></div>
<div rect="22,13,148,26"><text id="tag" style="font-family: pixel16; text-align: center; color: #ffe464">ƯU ĐÃI</text></div>
<div rect="20,13,16,26"><text id="leftmark" style="font-family: pixel16; text-align: center; color: #6bdac7">[</text></div>
<div rect="156,13,16,26"><text id="rightmark" style="font-family: pixel16; text-align: center; color: #6bdac7">]</text></div>
</scene>
<script seed="37">
import { wordbrackets_add, wordbrackets_setup, wordbrackets_step } from "typo/word-brackets";
function init() {
  wordbrackets_add(#tag);
  wordbrackets_add(#leftmark);
  wordbrackets_add(#rightmark);
  wordbrackets_setup(4500ms, 20);
}
function update(dt: time) {
  wordbrackets_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-word-brackets.dom](../../TESTS/scenes/typo-word-brackets.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/word-brackets`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
