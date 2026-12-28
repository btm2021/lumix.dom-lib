# typo/orbit-shadow 0.1.0

Bản chữ màu sẫm chạy theo vòng tròn nhỏ dưới bản chữ chính. Viền nổi dịch chuyển như khi đổi góc chiếu sáng, không làm xê dịch nội dung.

## API

- `orbitshadow_add(e: el)`
- `orbitshadow_setup(periodIn: time, distanceIn: int)`
- `orbitshadow_step(dt: time)`

Trong `init()`, gọi `orbitshadow_add` theo thứ tự đọc rồi `orbitshadow_setup`. Trong `update(dt)`, gọi `orbitshadow_step(dt)` một lần mỗi khung. Cho mỗi nhãn, đặt hai lớp trùng nhau và gọi `orbitshadow_add` cho bản bóng trước, mặt chữ sau. Mỗi cặp dùng cùng nội dung, cùng cỡ chữ. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `y`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `5400` | 2000–16000 | Chu kỳ (ms) |
| `distance` | `3` | 1–5 | Bán kính bóng (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #190917"></div>
<div id="rl" rect="7,52,20,1" style="background: #d493ad"></div>
<div id="rr" rect="165,52,20,1" style="background: #d493ad"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #d493ad">Xưởng in thủ công</text></div>
<div rect="4,13,184,26"><text id="w0" style="font-family: pixel16; text-align: center; color: #8c316f">IN NỔI</text></div>
<div rect="4,13,184,26"><text id="w1" style="font-family: pixel16; text-align: center; color: #ffed9e">IN NỔI</text></div>
</scene>
<script seed="37">
import { orbitshadow_add, orbitshadow_setup, orbitshadow_step } from "typo/orbit-shadow";
function init() {
  orbitshadow_add(#w0);
  orbitshadow_add(#w1);
  orbitshadow_setup(5400ms, 3);
}
function update(dt: time) {
  orbitshadow_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-orbit-shadow.dom](../../TESTS/scenes/typo-orbit-shadow.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/orbit-shadow`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
