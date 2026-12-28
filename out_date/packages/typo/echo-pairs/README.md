# typo/echo-pairs 0.1.0

Từ tâm tiêu đề, từng cặp ký tự đối xứng nảy lên. Mỗi cặp để lại một nhịp vọng nhỏ trước khi ổn định.

## API

- `echopairs_add(e: el)`
- `echopairs_setup(baseIn: color, accentIn: color, periodIn: time, distanceIn: int)`
- `echopairs_step(dt: time)`

Trong `init()`, gọi `echopairs_add` theo thứ tự đọc rồi `echopairs_setup`. Trong `update(dt)`, gọi `echopairs_step(dt)` một lần mỗi khung. Dùng 5–12 ký tự. Chừa khoảng phía trên chữ bằng độ cao bật. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `y`, `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `base` | `#68dcca` | #RRGGBB | Màu chữ |
| `accent` | `#fff1b4` | #RRGGBB | Màu nhấn |
| `period` | `4750` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `9` | 2–12 | Biên độ (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #031d1a"></div>
<div id="rl" rect="7,52,38,1" style="background: #e5bd72"></div>
<div id="rr" rect="147,52,38,1" style="background: #e5bd72"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #e5bd72">Đêm nhạc mộc</text></div>
<div rect="20,13,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ffe1a9">T</text></div>
<div rect="35,13,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ffe1a9">I</text></div>
<div rect="50,13,18,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ffe1a9">Ế</text></div>
<div rect="67,13,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ffe1a9">N</text></div>
<div rect="82,13,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ffe1a9">G</text></div>
<div rect="110,13,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ffe1a9">V</text></div>
<div rect="125,13,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #ffe1a9">A</text></div>
<div rect="140,13,16,26"><text id="l7" style="font-family: pixel16; text-align: center; color: #ffe1a9">N</text></div>
<div rect="155,13,16,26"><text id="l8" style="font-family: pixel16; text-align: center; color: #ffe1a9">G</text></div>
</scene>
<script seed="37">
import { echopairs_add, echopairs_setup, echopairs_step } from "typo/echo-pairs";
function init() {
  echopairs_add(#l0);
  echopairs_add(#l1);
  echopairs_add(#l2);
  echopairs_add(#l3);
  echopairs_add(#l4);
  echopairs_add(#l5);
  echopairs_add(#l6);
  echopairs_add(#l7);
  echopairs_add(#l8);
  echopairs_setup(#68dcca, #fff1b4, 4750ms, 9);
}
function update(dt: time) {
  echopairs_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-echo-pairs.dom](../../TESTS/scenes/typo-echo-pairs.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/echo-pairs`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
