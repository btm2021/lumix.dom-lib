# typo/stair-run 0.1.0

Một bậc ngắn được dựng thêm mỗi nhịp, sau đó các bậc thu lại từ trên xuống. Dùng khi cần gợi hướng đi lên.

## API

- `stairrun_add(e: el)`
- `stairrun_setup(periodIn: time, distanceIn: int)`
- `stairrun_step(dt: time)`

Trong `init()`, gọi `stairrun_add` theo thứ tự đọc rồi `stairrun_setup`. Trong `update(dt)`, gọi `stairrun_step(dt)` một lần mỗi khung. Nên dùng 4–8 chữ. Mốc bên trái giữ nguyên, mốc bên phải được nâng tối đa `distance`. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `y`, `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `6400` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `12` | 4–16 | Tổng độ nâng (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #151208"></div>
<div id="rl" rect="7,52,27,1" style="background: #efab64"></div>
<div id="rr" rect="158,52,27,1" style="background: #efab64"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #efab64">Phòng trưng bày</text></div>
<div rect="28,20,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ffcb50">T</text></div>
<div rect="45,20,18,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ffcb50">Ầ</text></div>
<div rect="64,20,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ffcb50">N</text></div>
<div rect="81,20,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ffcb50">G</text></div>
<div rect="113,20,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ffcb50">H</text></div>
<div rect="130,20,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ffcb50">A</text></div>
<div rect="147,20,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #ffcb50">I</text></div>
</scene>
<script seed="37">
import { stairrun_add, stairrun_setup, stairrun_step } from "typo/stair-run";
function init() {
  stairrun_add(#l0);
  stairrun_add(#l1);
  stairrun_add(#l2);
  stairrun_add(#l3);
  stairrun_add(#l4);
  stairrun_add(#l5);
  stairrun_add(#l6);
  stairrun_setup(6400ms, 12);
}
function update(dt: time) {
  stairrun_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-stair-run.dom](../../TESTS/scenes/typo-stair-run.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/stair-run`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
