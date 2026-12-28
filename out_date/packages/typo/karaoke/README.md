# typo/karaoke 0.1.0

Mỗi âm tiết đã hát giữ màu vàng cho tới cuối câu. Sau một khoảng ngân, cả dòng cùng trở về màu ban đầu. Khác vệt quét chỉ sáng ở đầu chạy.

## API

- `karaoke_add(e: el)`
- `karaoke_setup(baseIn: color, accentIn: color, periodIn: time)`
- `karaoke_step(dt: time)`

Trong `init()`, gọi `karaoke_add` theo thứ tự đọc rồi `karaoke_setup`. Trong `update(dt)`, gọi `karaoke_step(dt)` một lần mỗi khung. Đăng ký từng từ nếu muốn nhịp theo âm tiết; hoặc từng ký tự để chuyển màu mượt hơn. Đây là nhịp mẫu, không phân tích âm thanh. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `base` | `#8eacfd` | #RRGGBB | Màu chữ |
| `accent` | `#ffdf42` | #RRGGBB | Màu nhấn |
| `period` | `6600` | 3200–16000 | Chu kỳ (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0f1120"></div>
<div id="rl" rect="7,52,24,1" style="background: #ab97fc"></div>
<div id="rr" rect="161,52,24,1" style="background: #ab97fc"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #ab97fc">Câu hát ven sông</text></div>
<div rect="32,14,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #8eacfd">N</text></div>
<div rect="48,14,18,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #8eacfd">Ắ</text></div>
<div rect="66,14,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #8eacfd">N</text></div>
<div rect="82,14,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #8eacfd">G</text></div>
<div rect="112,14,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #8eacfd">L</text></div>
<div rect="128,14,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #8eacfd">Ê</text></div>
<div rect="144,14,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #8eacfd">N</text></div>
</scene>
<script seed="37">
import { karaoke_add, karaoke_setup, karaoke_step } from "typo/karaoke";
function init() {
  karaoke_add(#l0);
  karaoke_add(#l1);
  karaoke_add(#l2);
  karaoke_add(#l3);
  karaoke_add(#l4);
  karaoke_add(#l5);
  karaoke_add(#l6);
  karaoke_setup(#8eacfd, #ffdf42, 6600ms);
}
function update(dt: time) {
  karaoke_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-karaoke.dom](../../TESTS/scenes/typo-karaoke.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/karaoke`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
