# typo/anaglyph 0.1.0

Hai lớp chữ đỏ và lục lam trượt ngược hướng như lệch bản in. Lớp trắng giữ nguyên để tiêu đề không biến mất.

## API

- `anaglyph_add(e: el)`
- `anaglyph_setup(periodIn: time, distanceIn: int)`
- `anaglyph_step(dt: time)`

Trong `init()`, gọi `anaglyph_add` theo thứ tự đọc rồi `anaglyph_setup`. Trong `update(dt)`, gọi `anaglyph_step(dt)` một lần mỗi khung. Mỗi nhóm gồm ba hộp trùng nhau, theo thứ tự đỏ, lục lam, trắng. Giữ độ lệch nhỏ hơn nửa bề rộng chữ. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `y`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `5600` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `3` | 1–6 | Độ tách màu (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #130c20"></div>
<div id="rl" rect="7,52,17,1" style="background: #ec83b8"></div>
<div id="rr" rect="168,52,17,1" style="background: #ec83b8"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #ec83b8">Rạp phim cuối tuần</text></div>
<div rect="4,13,184,26"><text id="w0" style="font-family: pixel16; text-align: center; color: #ff244e">ĐÊM PHIM</text></div>
<div rect="4,13,184,26"><text id="w1" style="font-family: pixel16; text-align: center; color: #14c8e5">ĐÊM PHIM</text></div>
<div rect="4,13,184,26"><text id="w2" style="font-family: pixel16; text-align: center; color: #fff4ff">ĐÊM PHIM</text></div>
</scene>
<script seed="37">
import { anaglyph_add, anaglyph_setup, anaglyph_step } from "typo/anaglyph";
function init() {
  anaglyph_add(#w0);
  anaglyph_add(#w1);
  anaglyph_add(#w2);
  anaglyph_setup(5600ms, 3);
}
function update(dt: time) {
  anaglyph_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-anaglyph.dom](../../TESTS/scenes/typo-anaglyph.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/anaglyph`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
