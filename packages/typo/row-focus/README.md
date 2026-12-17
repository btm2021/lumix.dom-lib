# typo/row-focus 0.1.0

Tên hàng và giá cùng sáng lên theo hàng. Vạch xanh di chuyển dọc mép trái; hai cột đứng yên, tránh gây nhầm giá.

## API

- `rowfocus_add(e: el)`
- `rowfocus_setup(baseIn: color, accentIn: color, periodIn: time)`
- `rowfocus_step(dt: time)`

Trong `init()`, gọi `rowfocus_add` theo thứ tự đọc rồi `rowfocus_setup`. Trong `update(dt)`, gọi `rowfocus_step(dt)` một lần mỗi khung. Thêm từng cặp tên và giá từ trên xuống, rồi thêm vạch chỉ thị cạnh dòng đầu. Dùng từ 2 đến 11 dòng; đúng một vạch. Chỉ tên và giá đổi màu, chỉ vạch thay đổi tọa độ. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `y`, `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `base` | `#89a2bd` | #RRGGBB | Màu chữ |
| `accent` | `#ffda77` | #RRGGBB | Màu nhấn |
| `period` | `2900` | 2300–8000 | Thời gian mỗi hàng (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0c191d"></div>
<div rect="24,5,82,13"><text id="t0" style="font-family: pixel8; text-align: center; color: #ffc968">Cà phê đen</text></div>
<div rect="115,5,56,13"><text id="v0" style="font-family: pixel8; text-align: center; color: #ffc968">25.000</text></div>
<div rect="24,23,82,13"><text id="t1" style="font-family: pixel8; text-align: center; color: #ffc968">Trà đen</text></div>
<div rect="115,23,56,13"><text id="v1" style="font-family: pixel8; text-align: center; color: #ffc968">30.000</text></div>
<div rect="24,41,82,13"><text id="t2" style="font-family: pixel8; text-align: center; color: #ffc968">Mơ đá</text></div>
<div rect="115,41,56,13"><text id="v2" style="font-family: pixel8; text-align: center; color: #ffc968">35.000</text></div>
<div id="pin" rect="15,8,4,8" style="background: #66efb0"></div>
</scene>
<script seed="37">
import { rowfocus_add, rowfocus_setup, rowfocus_step } from "typo/row-focus";
function init() {
  rowfocus_add(#t0);
  rowfocus_add(#v0);
  rowfocus_add(#t1);
  rowfocus_add(#v1);
  rowfocus_add(#t2);
  rowfocus_add(#v2);
  rowfocus_add(#pin);
  rowfocus_setup(#89a2bd, #ffda77, 2900ms);
}
function update(dt: time) {
  rowfocus_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-row-focus.dom](../../TESTS/scenes/typo-row-focus.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/row-focus`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
