# typo/crossroads 0.1.0

Hai điểm đến rời vị trí, lách qua nhau trên hai cung cao thấp rồi đổi chỗ. Nội dung không cần ghi lại lúc chạy.

## API

- `crossroads_add(e: el)`
- `crossroads_setup(periodIn: time, distanceIn: int)`
- `crossroads_step(dt: time)`

Trong `init()`, gọi `crossroads_add` theo thứ tự đọc rồi `crossroads_setup`. Trong `update(dt)`, gọi `crossroads_step(dt)` một lần mỗi khung. Đăng ký từng cặp nhãn ngắn đặt cùng cao độ. Không dùng cho tên và giá cần giữ thứ tự. Chừa khoảng trên, dưới bằng `distance`. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `y`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `11300` | 8000–16000 | Chu kỳ (ms) |
| `distance` | `15` | 10–17 | Độ cao cung (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #131423"></div>
<div rect="6,17,76,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ff90a3">HUẾ</text></div>
<div rect="110,17,76,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #67e4ff">HỘI AN</text></div>
</scene>
<script seed="37">
import { crossroads_add, crossroads_setup, crossroads_step } from "typo/crossroads";
function init() {
  crossroads_add(#l0);
  crossroads_add(#l1);
  crossroads_setup(11300ms, 15);
}
function update(dt: time) {
  crossroads_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-crossroads.dom](../../TESTS/scenes/typo-crossroads.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/crossroads`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
