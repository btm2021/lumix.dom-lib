# typo/lean-brake 0.1.0

Phanh kiểu hoạt hình: chữ lao vào từ bên phải, nghiêng về phía trước như người chạy (`warp="rows ramp 40 0"`: hàng trên lệch nhiều
hơn hàng dưới), phanh gấp ở giữa, đỉnh chữ văng quá đà rồi bật lại, lắc vài nhịp tắt dần về thẳng đứng; đứng đọc; cuối chu kỳ chữ
nghiêng ngả ra sau lấy đà rồi phóng ra bên trái. Một chữ "động" đầy nhân cách cho giao hàng nhanh, khuyến mãi chớp nhoáng.

**Khác gì gói gần nhất:** `typo/slide-in` trượt vào thẳng; `typo/rubber-band` co giãn vị trí từng chữ; gói này nghiêng thân chữ (cắt xiên theo hàng) theo quán tính lúc chạy và phanh.

## Dùng

Chữ có `warp="rows ramp L 0"` với L ≥ chiều cao hộp chữ + vài px (hàng ngoài đoạn L bị quấn; cảnh thử: hộp + 8), hộp `<div>` rộng cả vùng chạy, cho `leanbrake_add(e)` (tối đa 8,
cùng nhịp), `leanbrake_setup(period, lean)` trong `init()`, `leanbrake_step(dt)` trong `update()`.

## API

- `leanbrake_add(e: el)`
- `leanbrake_setup(period: time, lean: int)`
- `leanbrake_step(dt: time)`

| Tham số (`leanbrake_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 5200 | 2500..16000 | Chu kỳ (ms) |
| `lean` | 8 | 1..20 | Độ nghiêng khi chạy (px ở đỉnh) |

## Cần (`needs` trong lumix.json)

- `text-warp`: thuộc tính `warp=` của chữ và `warp_amp`/`warp_phase` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-lean-brake.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #06060a"></div>
<div rect="0,13,192,39"><text id="lb" class="k" warp="rows ramp 47 0" style="font-family: be-vietnam; font-size: 30px; color: #ff5040; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { leanbrake_add, leanbrake_setup, leanbrake_step } from "typo/lean-brake";
function init() {
  leanbrake_add(#lb);
  leanbrake_setup(5200ms, 8);
}
function update(dt: time) { leanbrake_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 8 bước VM/khung, 0 lần cắt; cảnh thử dùng **2 giá trị script**
(trần 256 mỗi cảnh). Mỗi phần tử 2 giá trị (`x`, `warp_amp`).
