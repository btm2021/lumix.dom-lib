# typo/neon-flicker 0.1.0

Dòng chữ lên đèn theo từng cụm, hơi sụt sáng hai nhịp rồi ổn định hẳn. Không chớp tắt toàn biển.

## API

- `neonflicker_add(e: el)`
- `neonflicker_setup(durationIn: time)`
- `neonflicker_step(dt: time)`

Trong `init()`, gọi `neonflicker_add` theo thứ tự đọc rồi `neonflicker_setup`. Trong `update(dt)`, gọi `neonflicker_step(dt)` một lần mỗi khung. Đăng ký từng ký tự. Đèn không lặp khi đã sáng ổn định. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `alpha`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `duration` | `2700` | 2400–9000 | Thời gian chạy (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #110a21"></div>
<div id="rl" rect="7,52,24,1" style="background: #968ef9"></div>
<div id="rr" rect="161,52,24,1" style="background: #968ef9"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #968ef9">Mở cửa tới khuya</text></div>
<div rect="42,13,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ff70c2">P</text></div>
<div rect="57,13,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ff70c2">H</text></div>
<div rect="72,13,18,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ff70c2">Ố</text></div>
<div rect="102,13,18,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ff70c2">Đ</text></div>
<div rect="119,13,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ff70c2">Ê</text></div>
<div rect="134,13,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ff70c2">M</text></div>
</scene>
<script seed="37">
import { neonflicker_add, neonflicker_setup, neonflicker_step } from "typo/neon-flicker";
function init() {
  neonflicker_add(#l0);
  neonflicker_add(#l1);
  neonflicker_add(#l2);
  neonflicker_add(#l3);
  neonflicker_add(#l4);
  neonflicker_add(#l5);
  neonflicker_setup(2700ms);
}
function update(dt: time) {
  neonflicker_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-neon-flicker.dom](../../TESTS/scenes/typo-neon-flicker.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/neon-flicker`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
