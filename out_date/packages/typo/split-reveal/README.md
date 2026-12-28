# typo/split-reveal 0.1.0

Hai nửa tiêu đề tách từ hai phía, ghép chặt ở giữa, giữ đủ lâu để đọc rồi mở ra. Khoảng cách trong mỗi nửa luôn cố định.

## API

- `splitreveal_add(e: el)`
- `splitreveal_setup(periodIn: time, distanceIn: int)`
- `splitreveal_step(dt: time)`

Trong `init()`, gọi `splitreveal_add` theo thứ tự đọc rồi `splitreveal_setup`. Trong `update(dt)`, gọi `splitreveal_step(dt)` một lần mỗi khung. Nếu số phần tử lẻ, phần tử giữa đứng yên theo trục ngang. Chừa hai mép đủ rộng. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `alpha`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `6000` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `18` | 2–40 | Khoảng mở mỗi bên (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0a111e"></div>
<div id="rl" rect="7,52,31,1" style="background: #78bed4"></div>
<div id="rr" rect="154,52,31,1" style="background: #78bed4"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #78bed4">Xưởng thiết kế</text></div>
<div rect="36,13,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ffbd56">S</text></div>
<div rect="51,13,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ffbd56">Á</text></div>
<div rect="66,13,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ffbd56">N</text></div>
<div rect="81,13,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ffbd56">G</text></div>
<div rect="109,13,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ffbd56">T</text></div>
<div rect="124,13,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ffbd56">Ạ</text></div>
<div rect="139,13,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #ffbd56">O</text></div>
</scene>
<script seed="37">
import { splitreveal_add, splitreveal_setup, splitreveal_step } from "typo/split-reveal";
function init() {
  splitreveal_add(#l0);
  splitreveal_add(#l1);
  splitreveal_add(#l2);
  splitreveal_add(#l3);
  splitreveal_add(#l4);
  splitreveal_add(#l5);
  splitreveal_add(#l6);
  splitreveal_setup(6000ms, 18);
}
function update(dt: time) {
  splitreveal_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-split-reveal.dom](../../TESTS/scenes/typo-split-reveal.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/split-reveal`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
