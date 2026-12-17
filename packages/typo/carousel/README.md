# typo/carousel 0.1.0

Ba nhãn đi theo quỹ đạo elip quanh tâm, luân phiên tiến ra trước. Dùng cho ba mặt hàng có tên ngắn.

## API

- `carousel_add(e: el)`
- `carousel_setup(periodIn: time, distanceIn: int)`
- `carousel_step(dt: time)`

Trong `init()`, gọi `carousel_add` theo thứ tự đọc rồi `carousel_setup`. Trong `update(dt)`, gọi `carousel_step(dt)` một lần mỗi khung. Cần ba nhãn trùng tâm, mỗi nhãn tối đa 5 chữ ở pixel16. Dành 17 px theo trục dọc và `distance` theo trục ngang. Khi nhãn nằm sau, độ sáng giảm để tạo chiều sâu. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `y`, `alpha`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `11500` | 8000–24000 | Chu kỳ (ms) |
| `distance` | `49` | 24–65 | Bán kính ngang (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #120b19"></div>
<div rect="4,19,184,26"><text id="w0" style="font-family: pixel16; text-align: center; color: #54f9d0">TRÀ</text></div>
<div rect="4,19,184,26"><text id="w1" style="font-family: pixel16; text-align: center; color: #ffdb64">SỮA</text></div>
<div rect="4,19,184,26"><text id="w2" style="font-family: pixel16; text-align: center; color: #ff76b1">KEM</text></div>
</scene>
<script seed="37">
import { carousel_add, carousel_setup, carousel_step } from "typo/carousel";
function init() {
  carousel_add(#w0);
  carousel_add(#w1);
  carousel_add(#w2);
  carousel_setup(11500ms, 49);
}
function update(dt: time) {
  carousel_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-carousel.dom](../../TESTS/scenes/typo-carousel.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/carousel`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
