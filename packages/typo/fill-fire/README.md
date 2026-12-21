# typo/fill-fire 0.1.0

Chữ cháy: chất liệu lửa (`fill=`, plasma đỏ cam vàng hoặc ảnh lửa) bốc lên nhanh trong lòng chữ, các hàng điểm ảnh của chữ rung
ngang nhẹ như hơi nóng (`warp="rows sine 12 1"`, pha chạy), thỉnh thoảng bùng (rung mạnh hơn một nhịp). Mép chữ vẫn đọc được vì
rung chỉ 1–2 px. Hợp quán lẩu, món cay, "giá sốc", "nóng hổi".

**Khác gì gói gần nhất:** `typo/fill-flow` chảy đều không rung; gói này ghép lửa bốc + rung hơi nóng theo hàng (warp) + nhịp bùng.

## Dùng

Chữ có `fill="..."` (lửa) và `warp="rows sine 12 1"` (12 = bước sóng px, 1 = biên độ khởi đầu). `fillfire_add(e)` (tối đa 16
phần tử), `fillfire_setup(rise, haze, tile_h)` trong `init()` (`tile_h` = bề cao ảnh lửa để lặp liền), `fillfire_step(dt)` trong `update()`.

## API

- `fillfire_add(e: el)`
- `fillfire_setup(rise: int, haze: int, tile_h: int)`
- `fillfire_step(dt: time)`

| Tham số (`fillfire_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `rise` | 40 | 5..150 | Tốc độ lửa bốc (px/giây) |
| `haze` | 1 | 0..3 | Rung hơi nóng (px) |
| `tile_h` | 64 | 1..4096 | Bề cao ảnh lửa (px) |

## Cần (`needs` trong lumix.json)

- `text-fill`: thuộc tính `fill=` của chữ và `fill_x`/`fill_y` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được
- `text-warp`: thuộc tính `warp=` của chữ và `warp_amp`/`warp_phase` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-fill-fire.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #000000"></div>
<div rect="0,10,192,44"><text id="fi" class="k" fill="plasma(#3a0000, #c01000, #ff6000, #ffc020, #fff0a0, #ffc020, #ff6000, #c01000) 64x64" warp="rows sine 12 1" style="font-family: be-vietnam; font-size: 34px; color: #ffffff; text-align: center">LẨU CAY</text></div>
</scene>
<script>
import { fillfire_add, fillfire_setup, fillfire_step } from "typo/fill-fire";
function init() {
  fillfire_add(#fi);
  fillfire_setup(40, 1, 64);
}
function update(dt: time) { fillfire_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 1 bước VM/khung, 0 lần cắt; cảnh thử dùng **3 giá trị script**
(trần 256 mỗi cảnh). Mỗi phần tử 3 giá trị (`fill_y`, `warp_phase`, `warp_amp`).
