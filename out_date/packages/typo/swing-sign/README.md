# typo/swing-sign 0.1.0

Biển treo: cả chữ nghiêng qua nghiêng lại như tấm bảng treo bằng hai sợi xích trước cửa hàng gặp gió: một mép chữ hạ xuống, mép kia
nâng lên (`warp="cols ramp 192 0"`: các cột lệch dọc theo đường thẳng qua tâm chữ), biên độ tắt dần, đứng yên đọc được, rồi một cơn
gió mới. Tuỳ chọn hai "sợi xích" (hai `<div>` dọc) co dãn theo mép bảng.

**Khác gì gói gần nhất:** `typo/pendulum`, `typo/s3d-counterweight` lắc các chữ cái bằng dời vị trí; gói này nghiêng cả khối chữ như một tấm bảng (cột lệch tuyến tính) có xích treo.

## Dùng

Chữ có `warp="cols ramp L 0"` với L = bề rộng hộp chữ (không nhỏ hơn: cột ngoài đoạn L bị quấn sang đầu kia của bảng; biên độ `tilt` đạt ở hai đầu hộp) cho `swingsign_add(e)` (tối đa 8, cùng nhịp). Tuỳ chọn hai
`<div>` dọc mảnh (xích) đặt trên hai mép chữ, chân xích chạm đỉnh chữ: `swingsign_chains(trái, phải)`. `swingsign_setup(gust, tilt,
swing)` trong `init()`, `swingsign_step(dt)` trong `update()`. Hộp `<div>` của chữ cao hơn chữ 2×tilt.

## API

- `swingsign_add(e: el)`
- `swingsign_chains(l: el, r: el)`
- `swingsign_setup(gust: time, tilt: int, swing: time)`
- `swingsign_step(dt: time)`

| Tham số (`swingsign_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `gust` | 6000 | 2000..30000 | Khoảng giữa hai cơn gió (ms) |
| `tilt` | 9 | 1..24 | Độ nghiêng lớn nhất (px ở hai đầu hộp chữ) |
| `swing` | 1300 | 500..4000 | Một nhịp đung đưa (ms) |

## Cần (`needs` trong lumix.json)

- `text-warp`: thuộc tính `warp=` của chữ và `warp_amp`/`warp_phase` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-swing-sign.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #05070a"></div>
<div id="cl" rect="48,0,1,21" style="background: #8a8a8a"></div>
<div id="cr" rect="144,0,1,21" style="background: #8a8a8a"></div>
<div rect="0,11,192,53"><text id="sg" class="k" warp="cols ramp 192 0" style="font-family: be-vietnam; font-size: 30px; color: #ffcc33; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { swingsign_add, swingsign_chains, swingsign_setup, swingsign_step } from "typo/swing-sign";
function init() {
  swingsign_add(#sg);
  swingsign_chains(#cl, #cr);
  swingsign_setup(6000ms, 9, 1300ms);
}
function update(dt: time) { swingsign_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 7 bước VM/khung, 0 lần cắt; cảnh thử dùng **3 giá trị script**
(trần 256 mỗi cảnh). Mỗi phần tử 1 giá trị (`warp_amp`); xích 2 (`h`).
