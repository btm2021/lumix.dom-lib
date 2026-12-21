# typo/holo-foil 0.1.0

Nhũ hologram: chữ nghiêng qua nghiêng lại rất nhẹ (`warp="rows ramp 64 0"`: hàng trên và hàng dưới lệch ngược nhau, như tấm thẻ
xoay quanh trục dọc) và cùng nhịp đó dải cầu vồng ánh kim (`fill=`) trượt chéo qua nét chữ, sáng nhất ở giữa động tác, như ánh
đèn lướt trên thẻ VIP / tem chống giả. Chậm, sang, không chớp.

**Khác gì gói gần nhất:** `typo/fill-flow` chảy đều một chiều; `typo/shimmer` đổi màu theo chữ cái; gói này nối ánh cầu vồng với độ nghiêng của chữ (trượt qua lại, cùng pha với nghiêng).

## Dùng

Chữ có `fill="linear-gradient(45deg, ...)"` và `warp="rows ramp 64 0"` cho `holofoil_add(e)` (tối đa 16), `holofoil_setup(period,
tilt, sweep)` trong `init()`, `holofoil_step(dt)` trong `update()`.

## API

- `holofoil_add(e: el)`
- `holofoil_setup(period: time, tilt: int, sweep: int)`
- `holofoil_step(dt: time)`

| Tham số (`holofoil_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 4000 | 1500..16000 | Chu kỳ nghiêng (ms) |
| `tilt` | 2 | 0..8 | Độ nghiêng (px ở đỉnh/chân chữ) |
| `sweep` | 40 | 4..200 | Quãng trượt cầu vồng (px) |

## Cần (`needs` trong lumix.json)

- `text-fill`: thuộc tính `fill=` của chữ và `fill_x`/`fill_y` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được
- `text-warp`: thuộc tính `warp=` của chữ và `warp_amp`/`warp_phase` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-holo-foil.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #000000"></div>
<div rect="0,10,192,44"><text id="ho" class="k" fill="linear-gradient(45deg, #ff60c0, #ffe070, #70ffb0, #60c0ff, #c070ff, #ffffff) 48x48" warp="rows ramp 64 0" style="font-family: be-vietnam; font-size: 34px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { holofoil_add, holofoil_setup, holofoil_step } from "typo/holo-foil";
function init() {
  holofoil_add(#ho);
  holofoil_setup(4000ms, 2, 40);
}
function update(dt: time) { holofoil_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 4 bước VM/khung, 0 lần cắt; cảnh thử dùng **3 giá trị script**
(trần 256 mỗi cảnh). Mỗi phần tử 3 giá trị (`fill_x`, `fill_y`, `warp_amp`).
