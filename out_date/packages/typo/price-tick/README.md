# typo/price-tick 0.1.0

Giá thay đổi mới được tô màu: tăng là xanh với dấu `^`, giảm là đỏ với dấu `v`. Khi hết nhịp báo, giá trở về màu trung tính. Giá bằng lần trước không kích hoạt lại.

## API

- `pricetick_add(e: el)`
- `pricetick_setup(durationIn: time)`
- `pricetick_set(value: int)`
- `pricetick_step(dt: time)`

Trong `init()`, gọi `pricetick_add` theo thứ tự đọc rồi `pricetick_setup`. Trong `update(dt)`, gọi `pricetick_step(dt)` một lần mỗi khung. Một hộp chữ động, `max="24"` và đủ chỗ cho chỉ báo cùng giá. Gọi `pricetick_set` khi nhận dữ liệu mới (0–999.999.999 đồng). Giá đầu là mốc, không có hướng. Cảnh ví dụ tự đổi số để thử cả hai chiều.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `duration` | `1100` | 500–4000 | Thời gian báo đổi giá (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0a111e"></div>
<div id="rl" rect="7,52,17,1" style="background: #f1b35e"></div>
<div id="rr" rect="168,52,17,1" style="background: #f1b35e"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #f1b35e">Đơn giá theo phiên</text></div>
<div rect="4,13,184,26"><text id="tag" max="24" style="font-family: pixel16; text-align: center; color: #ffeed4">29000</text></div>
</scene>
<script seed="37">
import { pricetick_add, pricetick_setup, pricetick_set, pricetick_step } from "typo/price-tick";
let ageDemo = 0;
function init() {
  pricetick_add(#tag);
  pricetick_setup(1100ms);
  pricetick_set(29000);
}
function update(dt: time) {
  pricetick_step(dt);
  ageDemo = (ageDemo + clamp(int(dt), 0, 100)) % 4800;
  pricetick_set(ageDemo < 1600 ? 29000 : (ageDemo < 3200 ? 32000 : 27000));
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-price-tick.dom](../../TESTS/scenes/typo-price-tick.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/price-tick`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
