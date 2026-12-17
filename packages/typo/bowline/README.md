# typo/bowline 0.1.0

Hai đầu chữ được ghim tại chỗ. Điểm giữa cong lên rồi võng xuống như dây cờ, không phải sóng sin chạy từ trái sang phải.

## API

- `bowline_add(e: el)`
- `bowline_setup(periodIn: time, distanceIn: int)`
- `bowline_step(dt: time)`

Trong `init()`, gọi `bowline_add` theo thứ tự đọc rồi `bowline_setup`. Trong `update(dt)`, gọi `bowline_step(dt)` một lần mỗi khung. Dùng ít nhất ba chữ. Chừa hai phía đường chân chữ bằng `distance`. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `y`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `5300` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `8` | 2–12 | Biên độ (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #061a27"></div>
<div id="rl" rect="7,52,27,1" style="background: #2ed6c5"></div>
<div id="rr" rect="158,52,27,1" style="background: #2ed6c5"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #2ed6c5">Lễ hội ven biển</text></div>
<div rect="44,13,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ffdf64">C</text></div>
<div rect="59,13,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ffdf64">H</text></div>
<div rect="74,13,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ffdf64">À</text></div>
<div rect="89,13,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ffdf64">O</text></div>
<div rect="117,13,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ffdf64">H</text></div>
<div rect="132,13,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ffdf64">È</text></div>
</scene>
<script seed="37">
import { bowline_add, bowline_setup, bowline_step } from "typo/bowline";
function init() {
  bowline_add(#l0);
  bowline_add(#l1);
  bowline_add(#l2);
  bowline_add(#l3);
  bowline_add(#l4);
  bowline_add(#l5);
  bowline_setup(5300ms, 8);
}
function update(dt: time) {
  bowline_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-bowline.dom](../../TESTS/scenes/typo-bowline.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/bowline`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
