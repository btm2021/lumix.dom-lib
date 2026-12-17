# typo/rise-fade 0.1.0

Từng chữ trôi lên và tan dần. Chữ mới từ dưới tiến về đúng vị trí, không đảo thứ tự đọc.

## API

- `risefade_add(e: el)`
- `risefade_setup(periodIn: time, distanceIn: int)`
- `risefade_step(dt: time)`

Trong `init()`, gọi `risefade_add` theo thứ tự đọc rồi `risefade_setup`. Trong `update(dt)`, gọi `risefade_step(dt)` một lần mỗi khung. Chừa khoảng trên và dưới bằng `distance`. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `y`, `alpha`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `6100` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `10` | 2–12 | Biên độ (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0a111e"></div>
<div id="rl" rect="7,52,38,1" style="background: #77b5ff"></div>
<div id="rr" rect="147,52,38,1" style="background: #77b5ff"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #77b5ff">Trà trái cây</text></div>
<div rect="28,13,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #80e1ff">M</text></div>
<div rect="43,13,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #80e1ff">Â</text></div>
<div rect="58,13,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #80e1ff">Y</text></div>
<div rect="86,13,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #80e1ff">T</text></div>
<div rect="101,13,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #80e1ff">R</text></div>
<div rect="116,13,18,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #80e1ff">Ắ</text></div>
<div rect="133,13,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #80e1ff">N</text></div>
<div rect="148,13,16,26"><text id="l7" style="font-family: pixel16; text-align: center; color: #80e1ff">G</text></div>
</scene>
<script seed="37">
import { risefade_add, risefade_setup, risefade_step } from "typo/rise-fade";
function init() {
  risefade_add(#l0);
  risefade_add(#l1);
  risefade_add(#l2);
  risefade_add(#l3);
  risefade_add(#l4);
  risefade_add(#l5);
  risefade_add(#l6);
  risefade_add(#l7);
  risefade_setup(6100ms, 10);
}
function update(dt: time) {
  risefade_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-rise-fade.dom](../../TESTS/scenes/typo-rise-fade.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/rise-fade`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
