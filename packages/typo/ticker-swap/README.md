# typo/ticker-swap 0.1.0

Các câu thay nhau trượt lên. Dòng cũ rời đi, dòng mới đi vào từ dưới và dừng ở cùng một đường chân chữ.

## API

- `tickerswap_add(e: el)`
- `tickerswap_setup(periodIn: time)`
- `tickerswap_step(dt: time)`

Trong `init()`, gọi `tickerswap_add` theo thứ tự đọc rồi `tickerswap_setup`. Trong `update(dt)`, gọi `tickerswap_step(dt)` một lần mỗi khung. Dùng 2–4 hộp chữ trùng vị trí, mỗi hộp một câu. Chừa hai dải trống trên và dưới. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `y`, `alpha`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `3500` | 2400–20000 | Thời gian cho mỗi câu (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0a111e"></div>
<div rect="4,18,184,26"><text id="w0" style="font-family: pixel16; text-align: center; color: #ffda78">BÁNH MÌ</text></div>
<div rect="4,18,184,26"><text id="w1" style="font-family: pixel16; text-align: center; color: #ff9971">CÀ PHÊ</text></div>
<div rect="4,18,184,26"><text id="w2" style="font-family: pixel16; text-align: center; color: #edfff7">SỮA TƯƠI</text></div>
</scene>
<script seed="37">
import { tickerswap_add, tickerswap_setup, tickerswap_step } from "typo/ticker-swap";
function init() {
  tickerswap_add(#w0);
  tickerswap_add(#w1);
  tickerswap_add(#w2);
  tickerswap_setup(3500ms);
}
function update(dt: time) {
  tickerswap_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-ticker-swap.dom](../../TESTS/scenes/typo-ticker-swap.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/ticker-swap`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
