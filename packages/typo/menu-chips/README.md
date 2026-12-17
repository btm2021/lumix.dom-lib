# typo/menu-chips 0.1.0

Nền mục được chọn sáng lên trong khi chữ đổi sang mực tối. Trước khi sang mục tiếp, màu nền và chữ trở lại trạng thái nghỉ.

## API

- `menuchips_add(e: el)`
- `menuchips_setup(periodIn: time)`
- `menuchips_step(dt: time)`

Trong `init()`, gọi `menuchips_add` theo thứ tự đọc rồi `menuchips_setup`. Trong `update(dt)`, gọi `menuchips_step(dt)` một lần mỗi khung. Đăng ký nền chữ nhật rồi nhãn của mỗi mục, tối đa 12 cặp. Nên dùng nền màu sáng để chữ tối có đủ tương phản. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `alpha`, `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `3000` | 1800–8000 | Thời gian mỗi mục (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #16161c"></div>
<div id="rl" rect="7,52,24,1" style="background: #f7b671"></div>
<div id="rr" rect="161,52,24,1" style="background: #f7b671"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #f7b671">Thực đơn hôm nay</text></div>
<div id="b0" rect="8,9,56,32" style="background: #ff9660"></div>
<div rect="8,11,56,26"><text id="t0" style="font-family: pixel16; text-align: center; color: #ff9660">CƠM</text></div>
<div id="b1" rect="68,9,56,32" style="background: #69f1d5"></div>
<div rect="68,11,56,26"><text id="t1" style="font-family: pixel16; text-align: center; color: #69f1d5">PHỞ</text></div>
<div id="b2" rect="128,9,56,32" style="background: #d981ff"></div>
<div rect="128,11,56,26"><text id="t2" style="font-family: pixel16; text-align: center; color: #d981ff">BÚN</text></div>
</scene>
<script seed="37">
import { menuchips_add, menuchips_setup, menuchips_step } from "typo/menu-chips";
function init() {
  menuchips_add(#b0);
  menuchips_add(#t0);
  menuchips_add(#b1);
  menuchips_add(#t1);
  menuchips_add(#b2);
  menuchips_add(#t2);
  menuchips_setup(3000ms);
}
function update(dt: time) {
  menuchips_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-menu-chips.dom](../../TESTS/scenes/typo-menu-chips.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/menu-chips`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
