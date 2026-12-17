# typo/reading-lens 0.1.0

Khoảng cách giữa các chữ giãn nhẹ quanh điểm đọc rồi trở lại bình thường. Ký tự ở tâm được nhấc lên và đổi màu.

## API

- `readinglens_add(e: el)`
- `readinglens_setup(baseIn: color, accentIn: color, periodIn: time, distanceIn: int)`
- `readinglens_step(dt: time)`

Trong `init()`, gọi `readinglens_add` theo thứ tự đọc rồi `readinglens_setup`. Trong `update(dt)`, gọi `readinglens_step(dt)` một lần mỗi khung. Dùng khoảng cách giữa hai ký tự tối thiểu bằng độ giãn. Giảm `distance` cho chữ dày. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `y`, `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `base` | `#77d0ff` | #RRGGBB | Màu chữ |
| `accent` | `#ffdf6b` | #RRGGBB | Màu nhấn |
| `period` | `5500` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `5` | 2–9 | Độ giãn (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0a111e"></div>
<div id="rl" rect="7,52,17,1" style="background: #6edba6"></div>
<div id="rr" rect="168,52,17,1" style="background: #6edba6"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #6edba6">Mỗi ngày một trang</text></div>
<div rect="25,14,18,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #77d0ff">Đ</text></div>
<div rect="45,14,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #77d0ff">Ọ</text></div>
<div rect="63,14,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #77d0ff">C</text></div>
<div rect="97,14,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #77d0ff">C</text></div>
<div rect="115,14,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #77d0ff">H</text></div>
<div rect="133,14,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #77d0ff">Ậ</text></div>
<div rect="151,14,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #77d0ff">M</text></div>
</scene>
<script seed="37">
import { readinglens_add, readinglens_setup, readinglens_step } from "typo/reading-lens";
function init() {
  readinglens_add(#l0);
  readinglens_add(#l1);
  readinglens_add(#l2);
  readinglens_add(#l3);
  readinglens_add(#l4);
  readinglens_add(#l5);
  readinglens_add(#l6);
  readinglens_setup(#77d0ff, #ffdf6b, 5500ms, 5);
}
function update(dt: time) {
  readinglens_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-reading-lens.dom](../../TESTS/scenes/typo-reading-lens.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/reading-lens`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
