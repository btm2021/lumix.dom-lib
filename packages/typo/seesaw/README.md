# typo/seesaw 0.1.0

Dòng chữ nghiêng qua lại như bập bênh; đầu nào nhô lên sẽ được tô sáng. Dòng có số chữ lẻ giữ ký tự chính giữa cố định.

## API

- `seesaw_add(e: el)`
- `seesaw_setup(baseIn: color, accentIn: color, periodIn: time, distanceIn: int)`
- `seesaw_step(dt: time)`

Trong `init()`, gọi `seesaw_add` theo thứ tự đọc rồi `seesaw_setup`. Trong `update(dt)`, gọi `seesaw_step(dt)` một lần mỗi khung. Dùng hai chữ trở lên, theo thứ tự trái sang phải. Chừa `distance` ở hai đầu. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `y`, `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `base` | `#5f9bff` | #RRGGBB | Màu chữ |
| `accent` | `#ffd455` | #RRGGBB | Màu nhấn |
| `period` | `5900` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `8` | 2–12 | Biên độ (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #101222"></div>
<div id="rl" rect="7,52,17,1" style="background: #a0b5ea"></div>
<div id="rr" rect="168,52,17,1" style="background: #a0b5ea"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #a0b5ea">Sân chơi cuối tuần</text></div>
<div rect="29,13,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ffe1a9">T</text></div>
<div rect="44,13,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ffe1a9">R</text></div>
<div rect="59,13,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ffe1a9">Á</text></div>
<div rect="74,13,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ffe1a9">I</text></div>
<div rect="102,13,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ffe1a9">P</text></div>
<div rect="117,13,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ffe1a9">H</text></div>
<div rect="132,13,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #ffe1a9">Ả</text></div>
<div rect="147,13,16,26"><text id="l7" style="font-family: pixel16; text-align: center; color: #ffe1a9">I</text></div>
</scene>
<script seed="37">
import { seesaw_add, seesaw_setup, seesaw_step } from "typo/seesaw";
function init() {
  seesaw_add(#l0);
  seesaw_add(#l1);
  seesaw_add(#l2);
  seesaw_add(#l3);
  seesaw_add(#l4);
  seesaw_add(#l5);
  seesaw_add(#l6);
  seesaw_add(#l7);
  seesaw_setup(#5f9bff, #ffd455, 5900ms, 8);
}
function update(dt: time) {
  seesaw_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-seesaw.dom](../../TESTS/scenes/typo-seesaw.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/seesaw`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
