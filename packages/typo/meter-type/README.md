# typo/meter-type 0.1.0

Mỗi chữ là một kênh: nét sáng ngắn phía dưới lên xuống theo tổng hai dao động. Đỉnh càng cao thì chữ càng ngả vàng.

## API

- `metertype_add(e: el)`
- `metertype_setup(baseIn: color, accentIn: color, periodIn: time, distanceIn: int)`
- `metertype_step(dt: time)`

Trong `init()`, gọi `metertype_add` theo thứ tự đọc rồi `metertype_setup`. Trong `update(dt)`, gọi `metertype_step(dt)` một lần mỗi khung. Mỗi chữ đi kèm một thanh chữ nhật bên dưới. Đăng ký xen kẽ chữ và thanh, tối đa 12 cặp. Không cần nguồn âm thanh. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `y`, `alpha`, `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `base` | `#50afa6` | #RRGGBB | Màu chữ |
| `accent` | `#ffdf73` | #RRGGBB | Màu nhấn |
| `period` | `6100` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `7` | 2–9 | Hành trình đỉnh (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0a111e"></div>
<div id="rl" rect="7,55,34,1" style="background: #72afbd"></div>
<div id="rr" rect="151,55,34,1" style="background: #72afbd"></div>
<div rect="0,48,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #72afbd">Đêm nhạc jazz</text></div>
<div rect="12,10,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ffde89">G</text></div>
<div id="m0" rect="15,40,8,3" style="background: #8bf097"></div>
<div rect="31,10,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ffde89">I</text></div>
<div id="m1" rect="34,40,8,3" style="background: #8bf097"></div>
<div rect="50,10,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ffde89">A</text></div>
<div id="m2" rect="53,40,8,3" style="background: #8bf097"></div>
<div rect="69,10,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ffde89">I</text></div>
<div id="m3" rect="72,40,8,3" style="background: #8bf097"></div>
<div rect="105,10,18,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ffde89">Đ</text></div>
<div id="m4" rect="108,40,10,3" style="background: #8bf097"></div>
<div rect="126,10,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ffde89">I</text></div>
<div id="m5" rect="129,40,8,3" style="background: #8bf097"></div>
<div rect="145,10,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #ffde89">Ệ</text></div>
<div id="m6" rect="148,40,8,3" style="background: #8bf097"></div>
<div rect="164,10,16,26"><text id="l7" style="font-family: pixel16; text-align: center; color: #ffde89">U</text></div>
<div id="m7" rect="167,40,8,3" style="background: #8bf097"></div>
</scene>
<script seed="37">
import { metertype_add, metertype_setup, metertype_step } from "typo/meter-type";
function init() {
  metertype_add(#l0);
  metertype_add(#m0);
  metertype_add(#l1);
  metertype_add(#m1);
  metertype_add(#l2);
  metertype_add(#m2);
  metertype_add(#l3);
  metertype_add(#m3);
  metertype_add(#l4);
  metertype_add(#m4);
  metertype_add(#l5);
  metertype_add(#m5);
  metertype_add(#l6);
  metertype_add(#m6);
  metertype_add(#l7);
  metertype_add(#m7);
  metertype_setup(#50afa6, #ffdf73, 6100ms, 7);
}
function update(dt: time) {
  metertype_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-meter-type.dom](../../TESTS/scenes/typo-meter-type.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/meter-type`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
