# typo/flash 0.1.0

Ánh trắng phủ nhanh rồi dịu về đúng màu đã chọn. Dùng lúc công bố tên hoặc mức giảm giá, không nhấp nháy liên tục.

## API

- `flash_add(e: el)`
- `flash_setup(baseIn: color, durationIn: time)`
- `flash_step(dt: time)`

Trong `init()`, gọi `flash_add` theo thứ tự đọc rồi `flash_setup`. Trong `update(dt)`, gọi `flash_step(dt)` một lần mỗi khung. Chạy một lần. Gọi lại `flash_setup` để phát tiếp. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `base` | `#ff8744` | #RRGGBB | Màu chữ cuối |
| `duration` | `1150` | 500–5000 | Thời gian chạy (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0a111e"></div>
<div id="rl" rect="7,52,31,1" style="background: #edab80"></div>
<div id="rr" rect="154,52,31,1" style="background: #edab80"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #edab80">Bộ sưu tập mới</text></div>
<div rect="28,13,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ffe1a9">B</text></div>
<div rect="43,13,18,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ffe1a9">Ừ</text></div>
<div rect="60,13,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ffe1a9">N</text></div>
<div rect="75,13,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ffe1a9">G</text></div>
<div rect="103,13,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ffe1a9">S</text></div>
<div rect="118,13,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ffe1a9">Á</text></div>
<div rect="133,13,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #ffe1a9">N</text></div>
<div rect="148,13,16,26"><text id="l7" style="font-family: pixel16; text-align: center; color: #ffe1a9">G</text></div>
</scene>
<script seed="37">
import { flash_add, flash_setup, flash_step } from "typo/flash";
function init() {
  flash_add(#l0);
  flash_add(#l1);
  flash_add(#l2);
  flash_add(#l3);
  flash_add(#l4);
  flash_add(#l5);
  flash_add(#l6);
  flash_add(#l7);
  flash_setup(#ff8744, 1150ms);
}
function update(dt: time) {
  flash_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-flash.dom](../../TESTS/scenes/typo-flash.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/flash`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
