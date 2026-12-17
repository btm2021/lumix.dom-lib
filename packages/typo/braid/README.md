# typo/braid 0.1.0

Các chữ chẵn và lẻ tạo hai dải đan vào nhau. Dải ở phía trước sáng hơn, sau đó đổi vai.

## API

- `braid_add(e: el)`
- `braid_setup(baseIn: color, accentIn: color, periodIn: time, distanceIn: int)`
- `braid_step(dt: time)`

Trong `init()`, gọi `braid_add` theo thứ tự đọc rồi `braid_setup`. Trong `update(dt)`, gọi `braid_step(dt)` một lần mỗi khung. Chia từng ký tự. Mỗi cặp cùng pha chuyển động nhưng ngược hướng; không dùng chung track độ mờ. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `y`, `alpha`, `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `base` | `#ff836c` | #RRGGBB | Màu chữ |
| `accent` | `#64f5d2` | #RRGGBB | Màu nhấn |
| `period` | `5200` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `6` | 2–8 | Biên độ (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #131126"></div>
<div id="rl" rect="7,52,38,1" style="background: #a5afff"></div>
<div id="rr" rect="147,52,38,1" style="background: #a5afff"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #a5afff">Góc thủ công</text></div>
<div rect="34,13,18,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ff836c">Đ</text></div>
<div rect="54,13,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ff836c">A</text></div>
<div rect="72,13,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ff836c">N</text></div>
<div rect="106,13,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ff836c">L</text></div>
<div rect="124,13,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ff836c">E</text></div>
<div rect="142,13,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ff836c">N</text></div>
</scene>
<script seed="37">
import { braid_add, braid_setup, braid_step } from "typo/braid";
function init() {
  braid_add(#l0);
  braid_add(#l1);
  braid_add(#l2);
  braid_add(#l3);
  braid_add(#l4);
  braid_add(#l5);
  braid_setup(#ff836c, #64f5d2, 5200ms, 6);
}
function update(dt: time) {
  braid_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-braid.dom](../../TESTS/scenes/typo-braid.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/braid`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
