# typo/fill-water 0.1.0

Chữ dưới nước: các cột điểm ảnh của chữ nhấp nhô theo một con sóng chậm chạy ngang (`warp="cols sine 40 2"`), sóng thở to nhỏ;
chất liệu nước (plasma xanh hoặc ảnh) trôi xiên trong lòng chữ. Biên độ nhỏ (2 px) nên chữ vẫn đọc tốt. Hợp hồ bơi, nước uống,
du lịch biển, giặt ủi.

**Khác gì gói gần nhất:** `typo/wave` dời cả từng chữ cái lên xuống; gói này uốn từng cột điểm ảnh (nét chữ cong theo sóng) và trôi ảnh nước trong nét.

## Dùng

Chữ có `fill="..."` và `warp="cols sine 40 2"` (40 = bước sóng px). `fillwater_add(e)` (tối đa 16), `fillwater_setup(period, swell,
drift)` trong `init()`, `fillwater_step(dt)` trong `update()`. Hộp `<div>` của chữ cao hơn chữ vài px để sóng không bị cắt.

## API

- `fillwater_add(e: el)`
- `fillwater_setup(period: time, swell: int, drift: int)`
- `fillwater_step(dt: time)`

| Tham số (`fillwater_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 3200 | 1000..12000 | Chu kỳ sóng (ms) |
| `swell` | 2 | 0..6 | Độ nhấp nhô (px) |
| `drift` | 9 | 0..60 | Nước trôi (px/giây) |

## Cần (`needs` trong lumix.json)

- `text-fill`: thuộc tính `fill=` của chữ và `fill_x`/`fill_y` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được
- `text-warp`: thuộc tính `warp=` của chữ và `warp_amp`/`warp_phase` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-fill-water.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #000000"></div>
<div rect="0,10,192,45"><text id="wa" class="k" fill="plasma(#001a40, #0050c0, #10a0ff, #a0f0ff, #10a0ff, #0050c0) 96x48" warp="cols sine 40 2" style="font-family: be-vietnam; font-size: 30px; color: #ffffff; text-align: center">BIỂN XANH</text></div>
</scene>
<script>
import { fillwater_add, fillwater_setup, fillwater_step } from "typo/fill-water";
function init() {
  fillwater_add(#wa);
  fillwater_setup(3200ms, 2, 9);
}
function update(dt: time) { fillwater_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 5 bước VM/khung, 0 lần cắt; cảnh thử dùng **4 giá trị script**
(trần 256 mỗi cảnh). Mỗi phần tử 4 giá trị (`fill_x`, `fill_y`, `warp_phase`, `warp_amp`).
