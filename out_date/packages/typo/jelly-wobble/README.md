# typo/jelly-wobble 0.1.0

Chữ thạch: chữ rơi từ trên xuống (dời `y`), chạm đất thì các hàng điểm ảnh của chữ lắc ngang theo sóng sin (`warp="rows sine 48 0"`,
biên độ lớn rồi tắt dần theo dao động tắt dần, pha chạy), như khối thạch rung. Rung tắt hẳn, chữ đứng đọc; cuối chu kỳ chữ nhún một
nhịp rồi nảy lên ra khỏi hộp. Vui, hợp đồ ăn vặt, trà sữa, đồ chơi.

**Khác gì gói gần nhất:** `typo/rubber-band`, `typo/bounce-in` dời và nảy từng chữ cái (vị trí); gói này uốn nét chữ theo hàng (thân chữ lắc như thạch) bằng warp.

## Dùng

Chữ có `warp="rows sine 48 0"` (48 = bước sóng theo chiều cao, nên ≈ 1,5 lần chiều cao chữ) cho `jellywobble_add(e)` (tối đa 8 phần tử, cùng
nhịp). `jellywobble_setup(period, wobble)` trong `init()`, `jellywobble_step(dt)` trong `update()`. Chữ bị cắt bởi `<div>` của nó khi
rơi vào: hộp `<div>` cao bằng vùng rơi.

## API

- `jellywobble_add(e: el)`
- `jellywobble_setup(period: time, wobble: int)`
- `jellywobble_step(dt: time)`

| Tham số (`jellywobble_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 5000 | 2500..16000 | Chu kỳ (ms) |
| `wobble` | 5 | 1..16 | Độ rung lúc chạm (px) |

## Cần (`needs` trong lumix.json)

- `text-warp`: thuộc tính `warp=` của chữ và `warp_amp`/`warp_phase` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-jelly-wobble.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #100418"></div>
<div rect="0,0,192,54"><div rect="0,13,192,39"><text id="jw" class="k" warp="rows sine 48 0" style="font-family: be-vietnam; font-size: 30px; color: #ff70c0; text-align: center">GIẢM 50%</text></div></div>
</scene>
<script>
import { jellywobble_add, jellywobble_setup, jellywobble_step } from "typo/jelly-wobble";
function init() {
  jellywobble_add(#jw);
  jellywobble_setup(5000ms, 5);
}
function update(dt: time) { jellywobble_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 10 bước VM/khung, 0 lần cắt; cảnh thử dùng **3 giá trị script**
(trần 256 mỗi cảnh). Mỗi phần tử 3 giá trị (`y`, `warp_amp`, `warp_phase`).
