# typo/letter-glow 0.1.0

Ánh sáng lan qua từng ký tự. Hai bản sao mờ tỏa ra hai phía, trong khi mặt chữ phía trên đứng yên để vẫn đọc được.

## API

- `letterglow_add(e: el)`
- `letterglow_setup(periodIn: time)`
- `letterglow_step(dt: time)`

Trong `init()`, gọi `letterglow_add` theo thứ tự đọc rồi `letterglow_setup`. Trong `update(dt)`, gọi `letterglow_step(dt)` một lần mỗi khung. Mỗi ký tự dùng một bộ ba: hai bóng đặt dưới, mặt chữ đặt sau cùng trên cùng tọa độ. Đăng ký lần lượt bóng trái, bóng phải, mặt chữ cho từng bộ, tối đa 8 bộ. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `alpha`, `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `4900` | 2000–16000 | Chu kỳ (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #0b0f20"></div>
<div id="rl" rect="7,52,20,1" style="background: #78bed4"></div>
<div id="rr" rect="165,52,20,1" style="background: #78bed4"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #78bed4">Ánh sáng sân khấu</text></div>
<div rect="28,13,16,26"><text id="p0l0" style="font-family: pixel16; text-align: center; color: #207df6">L</text></div>
<div rect="45,13,18,26"><text id="p0l1" style="font-family: pixel16; text-align: center; color: #207df6">Ấ</text></div>
<div rect="64,13,16,26"><text id="p0l2" style="font-family: pixel16; text-align: center; color: #207df6">P</text></div>
<div rect="96,13,16,26"><text id="p0l3" style="font-family: pixel16; text-align: center; color: #207df6">L</text></div>
<div rect="113,13,16,26"><text id="p0l4" style="font-family: pixel16; text-align: center; color: #207df6">Á</text></div>
<div rect="130,13,16,26"><text id="p0l5" style="font-family: pixel16; text-align: center; color: #207df6">N</text></div>
<div rect="147,13,16,26"><text id="p0l6" style="font-family: pixel16; text-align: center; color: #207df6">H</text></div>
<div rect="28,13,16,26"><text id="p1l0" style="font-family: pixel16; text-align: center; color: #229dff">L</text></div>
<div rect="45,13,18,26"><text id="p1l1" style="font-family: pixel16; text-align: center; color: #229dff">Ấ</text></div>
<div rect="64,13,16,26"><text id="p1l2" style="font-family: pixel16; text-align: center; color: #229dff">P</text></div>
<div rect="96,13,16,26"><text id="p1l3" style="font-family: pixel16; text-align: center; color: #229dff">L</text></div>
<div rect="113,13,16,26"><text id="p1l4" style="font-family: pixel16; text-align: center; color: #229dff">Á</text></div>
<div rect="130,13,16,26"><text id="p1l5" style="font-family: pixel16; text-align: center; color: #229dff">N</text></div>
<div rect="147,13,16,26"><text id="p1l6" style="font-family: pixel16; text-align: center; color: #229dff">H</text></div>
<div rect="28,13,16,26"><text id="p2l0" style="font-family: pixel16; text-align: center; color: #74dfff">L</text></div>
<div rect="45,13,18,26"><text id="p2l1" style="font-family: pixel16; text-align: center; color: #74dfff">Ấ</text></div>
<div rect="64,13,16,26"><text id="p2l2" style="font-family: pixel16; text-align: center; color: #74dfff">P</text></div>
<div rect="96,13,16,26"><text id="p2l3" style="font-family: pixel16; text-align: center; color: #74dfff">L</text></div>
<div rect="113,13,16,26"><text id="p2l4" style="font-family: pixel16; text-align: center; color: #74dfff">Á</text></div>
<div rect="130,13,16,26"><text id="p2l5" style="font-family: pixel16; text-align: center; color: #74dfff">N</text></div>
<div rect="147,13,16,26"><text id="p2l6" style="font-family: pixel16; text-align: center; color: #74dfff">H</text></div>
</scene>
<script seed="37">
import { letterglow_add, letterglow_setup, letterglow_step } from "typo/letter-glow";
function init() {
  letterglow_add(#p0l0);
  letterglow_add(#p1l0);
  letterglow_add(#p2l0);
  letterglow_add(#p0l1);
  letterglow_add(#p1l1);
  letterglow_add(#p2l1);
  letterglow_add(#p0l2);
  letterglow_add(#p1l2);
  letterglow_add(#p2l2);
  letterglow_add(#p0l3);
  letterglow_add(#p1l3);
  letterglow_add(#p2l3);
  letterglow_add(#p0l4);
  letterglow_add(#p1l4);
  letterglow_add(#p2l4);
  letterglow_add(#p0l5);
  letterglow_add(#p1l5);
  letterglow_add(#p2l5);
  letterglow_add(#p0l6);
  letterglow_add(#p1l6);
  letterglow_add(#p2l6);
  letterglow_setup(4900ms);
}
function update(dt: time) {
  letterglow_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-letter-glow.dom](../../TESTS/scenes/typo-letter-glow.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/letter-glow`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
