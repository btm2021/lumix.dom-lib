# typo/heartbeat 0.1.0

Hai đỉnh sáng, nhịp sau nhẹ hơn nhịp đầu. Phần nghỉ vẫn giữ nguyên màu chữ, phù hợp biển sức khỏe.

## API

- `heartbeat_add(e: el)`
- `heartbeat_setup(baseIn: color, accentIn: color, periodIn: time)`
- `heartbeat_step(dt: time)`

Trong `init()`, gọi `heartbeat_add` theo thứ tự đọc rồi `heartbeat_setup`. Trong `update(dt)`, gọi `heartbeat_step(dt)` một lần mỗi khung. Dùng với một hộp chữ duy nhất để tiết kiệm lớp. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `base` | `#ff5683` | #RRGGBB | Màu chữ |
| `accent` | `#fff8c4` | #RRGGBB | Màu nhấn |
| `period` | `3200` | 2800–16000 | Chu kỳ (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #1b0812"></div>
<div id="rl" rect="7,52,20,1" style="background: #f8909b"></div>
<div id="rr" rect="165,52,20,1" style="background: #f8909b"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #f8909b">Ngày mới khỏe hơn</text></div>
<div rect="28,13,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ffe1a9">N</text></div>
<div rect="43,13,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ffe1a9">H</text></div>
<div rect="58,13,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ffe1a9">Ị</text></div>
<div rect="73,13,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ffe1a9">P</text></div>
<div rect="101,13,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ffe1a9">S</text></div>
<div rect="116,13,18,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ffe1a9">Ố</text></div>
<div rect="133,13,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #ffe1a9">N</text></div>
<div rect="148,13,16,26"><text id="l7" style="font-family: pixel16; text-align: center; color: #ffe1a9">G</text></div>
</scene>
<script seed="37">
import { heartbeat_add, heartbeat_setup, heartbeat_step } from "typo/heartbeat";
function init() {
  heartbeat_add(#l0);
  heartbeat_add(#l1);
  heartbeat_add(#l2);
  heartbeat_add(#l3);
  heartbeat_add(#l4);
  heartbeat_add(#l5);
  heartbeat_add(#l6);
  heartbeat_add(#l7);
  heartbeat_setup(#ff5683, #fff8c4, 3200ms);
}
function update(dt: time) {
  heartbeat_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-heartbeat.dom](../../TESTS/scenes/typo-heartbeat.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/heartbeat`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
