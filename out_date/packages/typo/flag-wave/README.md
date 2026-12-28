# typo/flag-wave 0.1.0

Chữ in trên lá cờ bay: các cột điểm ảnh của chữ gợn theo sóng chạy (`warp="cols sine 64 3"`), và một dải sáng tối cùng bước sóng
(`fill="linear-gradient(90deg, màu, sáng, màu, tối) 64x8"`) trượt cùng pha nên chỗ nếp cờ hướng lên thì sáng, chỗ chúc xuống thì
tối, như vải thật đón nắng. Một ý cho Quốc khánh, lễ hội, khai trương.

**Khác gì gói gần nhất:** `typo/wave` nhấp nhô từng chữ cái; `typo/fill-water` gợn không có bóng đổ theo nếp; gói này khoá pha giữa sóng uốn và vệt sáng tối (đổ bóng theo nếp vải).

## Dùng

Chữ có `warp="cols sine L A"` và `fill="linear-gradient(90deg, c, sáng, c, tối) Lx8"` với cùng L, cho `flagwave_add(e)` (tối đa 8),
`flagwave_setup(period, len, amp)` trong `init()` với `len` = L, `flagwave_step(dt)` trong `update()`. Hộp `<div>` cao hơn chữ 2·A.

## API

- `flagwave_add(e: el)`
- `flagwave_setup(period: time, wave_len: int, amp: int)`
- `flagwave_step(dt: time)`

| Tham số (`flagwave_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 1800 | 600..8000 | Một nhịp sóng (ms) |
| `len` | 64 | 16..256 | Bước sóng (px, bằng warp và ảnh bóng) |
| `amp` | 3 | 1..8 | Độ gợn (px) |

## Cần (`needs` trong lumix.json)

- `text-fill`: thuộc tính `fill=` của chữ và `fill_x`/`fill_y` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được
- `text-warp`: thuộc tính `warp=` của chữ và `warp_amp`/`warp_phase` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-flag-wave.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #04040a"></div>
<div rect="0,9,192,47"><text id="fw" class="k" fill="linear-gradient(90deg, #ff3030, #ffb0a0, #ff3030, #700000) 64x8" warp="cols sine 64 3" style="font-family: be-vietnam; font-size: 30px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { flagwave_add, flagwave_setup, flagwave_step } from "typo/flag-wave";
function init() {
  flagwave_add(#fw);
  flagwave_setup(1800ms, 64, 3);
}
function update(dt: time) { flagwave_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 3 bước VM/khung, 0 lần cắt; cảnh thử dùng **3 giá trị script**
(trần 256 mỗi cảnh). Mỗi phần tử 3 giá trị (`warp_phase`, `warp_amp`, `fill_x`).
