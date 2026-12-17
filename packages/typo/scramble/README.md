# typo/scramble 0.1.0

Một ô chữ hiện dãy mã ngắn rồi lần lượt mở khóa tiêu đề thật. Dữ liệu chỉ đổi sau mỗi bước giải mã; chữ đã mở không còn nhiễu.

## API

- `scramble_add(e: el)`
- `scramble_setup(durationIn: time)`
- `scramble_show(value: str(48)`
- `scramble_step(dt: time)`

Trong `init()`, gọi `scramble_add` theo thứ tự đọc rồi `scramble_setup`. Trong `update(dt)`, gọi `scramble_step(dt)` một lần mỗi khung. Dùng đúng một hộp chữ động có `max="48"`. Gọi `scramble_show` với chuỗi chuẩn hóa NFC tối đa 48 byte; trên 16 ký tự sẽ hiện ngay. Chừa chiều rộng cho cả mã tạm và kết quả. Không dùng như bộ tạo mã bảo mật.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `duration` | `2400` | 1600–8000 | Thời gian chạy (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0a111e"></div>
<div id="rl" rect="7,52,31,1" style="background: #b1ea97"></div>
<div id="rr" rect="154,52,31,1" style="background: #b1ea97"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #b1ea97">Mở khóa ưu đãi</text></div>
<div rect="4,13,184,26"><text id="code" max="48" style="font-family: pixel16; text-align: center; color: #75ffcb">MẬT MÃ</text></div>
</scene>
<script seed="37">
import { scramble_add, scramble_setup, scramble_show, scramble_step } from "typo/scramble";
function init() {
  scramble_add(#code);
  scramble_setup(2400ms);
  scramble_show("MẬT MÃ");
}
function update(dt: time) {
  scramble_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-scramble.dom](../../TESTS/scenes/typo-scramble.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/scramble`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
