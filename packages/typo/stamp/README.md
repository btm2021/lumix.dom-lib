# typo/stamp 0.1.0

Dòng thông báo hạ xuống như con dấu, nảy rất nhẹ hai lần rồi đứng yên. Phù hợp với một xác nhận đặt bàn.

## API

- `stamp_add(e: el)`
- `stamp_setup(durationIn: time)`
- `stamp_step(dt: time)`

Trong `init()`, gọi `stamp_add` theo thứ tự đọc rồi `stamp_setup`. Trong `update(dt)`, gọi `stamp_step(dt)` một lần mỗi khung. Chừa 8 px trên và 2 px bên phải chữ. Chạy một lần. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `y`, `alpha`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `duration` | `1000` | 800–3000 | Thời gian chạy (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0a111e"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #8ebdc6">Xin cảm ơn quý khách</text></div>
<div rect="19,13,18,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #31efba">Đ</text></div>
<div rect="36,13,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #31efba">Ã</text></div>
<div rect="64,13,18,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #31efba">Đ</text></div>
<div rect="81,13,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #31efba">Ặ</text></div>
<div rect="96,13,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #31efba">T</text></div>
<div rect="124,13,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #31efba">C</text></div>
<div rect="139,13,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #31efba">H</text></div>
<div rect="154,13,18,26"><text id="l7" style="font-family: pixel16; text-align: center; color: #31efba">Ỗ</text></div>
</scene>
<script seed="37">
import { stamp_add, stamp_setup, stamp_step } from "typo/stamp";
function init() {
  stamp_add(#l0);
  stamp_add(#l1);
  stamp_add(#l2);
  stamp_add(#l3);
  stamp_add(#l4);
  stamp_add(#l5);
  stamp_add(#l6);
  stamp_add(#l7);
  stamp_setup(1000ms);
}
function update(dt: time) {
  stamp_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-stamp.dom](../../TESTS/scenes/typo-stamp.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/stamp`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
