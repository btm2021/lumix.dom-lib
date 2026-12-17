# typo/spiral-in 0.1.0

Mỗi chữ xoắn một vòng quanh vị trí cuối rồi dừng. Các chữ khởi hành lệch pha, tạo cảm giác tách ra khỏi một vòng tròn.

## API

- `spiralin_add(e: el)`
- `spiralin_setup(durationIn: time, distanceIn: int)`
- `spiralin_step(dt: time)`

Trong `init()`, gọi `spiralin_add` theo thứ tự đọc rồi `spiralin_setup`. Trong `update(dt)`, gọi `spiralin_step(dt)` một lần mỗi khung. Chạy một lần. Chừa khoảng quanh dòng chữ, đặc biệt hai đầu; khi dừng, vị trí gốc được phục hồi. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `y`, `alpha`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `duration` | `3200` | 2200–8000 | Thời gian chạy (ms) |
| `distance` | `10` | 2–12 | Biên độ (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #130b29"></div>
<div id="rl" rect="7,52,34,1" style="background: #739df7"></div>
<div id="rr" rect="151,52,34,1" style="background: #739df7"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #739df7">Đêm thiên văn</text></div>
<div rect="41,14,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #e4b0ff">V</text></div>
<div rect="60,14,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #e4b0ff">Ũ</text></div>
<div rect="96,14,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #e4b0ff">T</text></div>
<div rect="115,14,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #e4b0ff">R</text></div>
<div rect="134,14,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #e4b0ff">Ụ</text></div>
</scene>
<script seed="37">
import { spiralin_add, spiralin_setup, spiralin_step } from "typo/spiral-in";
function init() {
  spiralin_add(#l0);
  spiralin_add(#l1);
  spiralin_add(#l2);
  spiralin_add(#l3);
  spiralin_add(#l4);
  spiralin_setup(3200ms, 10);
}
function update(dt: time) {
  spiralin_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-spiral-in.dom](../../TESTS/scenes/typo-spiral-in.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/spiral-in`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
