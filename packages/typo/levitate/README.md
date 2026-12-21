# typo/levitate 0.1.0

Chữ bay lơ lửng: mỗi chữ cái nhấp nhô lên xuống chậm theo sóng (lệch pha nhau một chút), dưới mỗi chữ có bóng đổ tối của chính nó
nằm trên "mặt đất": chữ càng lên cao thì bóng càng nhạt và lệch xa hơn (ánh sáng chéo), chữ hạ xuống thì bóng đậm và sát lại. Bóng
cho cảm giác khoảng cách thật giữa chữ và mặt nền, chiều sâu 3D chỉ bằng hai lớp.

**Khác gì gói gần nhất:** `typo/wave` nhấp nhô chữ cái không có bóng; `typo/orbit-shadow` có bóng quay vòng cố định; gói này nối độ cao của chữ với độ đậm và độ lệch của bóng (bay lên → bóng nhạt, xa).

## Dùng

Hai bản `text-split: char` cùng chữ: bản bóng (màu tối, đặt trước, hộp thấp hơn chữ 2–4 px: mặt đất) và bản chữ. Gọi `levitate_shadow(e)` cho từng mảnh bóng
và `levitate_add(e)` cho từng mảnh chữ (cùng thứ tự, tối đa 24), `levitate_setup(period, height, phase)` trong `init()`,
`levitate_step(dt)` trong `update()`.

## API

- `levitate_add(e: el)`
- `levitate_shadow(e: el)`
- `levitate_setup(period: time, height: int, phase: int)`
- `levitate_step(dt: time)`

| Tham số (`levitate_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 2400 | 1000..10000 | Một nhịp bồng bềnh (ms) |
| `height` | 5 | 1..12 | Độ bay lên (px) |
| `phase` | 40 | 0..180 | Lệch pha giữa các chữ (độ) |

## Cần (`needs` trong lumix.json)

- không (chạy trên compiler và card hiện có)

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-levitate.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #0a0614"></div>
<div rect="0,12,192,47"><text id="sd" class="c" style="font-family: be-vietnam; font-size: 30px; color: #6a3a90; text-align: center; text-split: char">GIẢM 50%</text></div>
<div rect="0,9,192,47"><text id="lv" class="k" style="font-family: be-vietnam; font-size: 30px; color: #ffe0ff; text-align: center; text-split: char">GIẢM 50%</text></div>
</scene>
<script>
import { levitate_add, levitate_shadow, levitate_setup, levitate_step } from "typo/levitate";
function init() {
  for (e, i in all(".c")) { levitate_shadow(e); }
  for (e, i in all(".k")) { levitate_add(e); }
  levitate_setup(2400ms, 5, 40);
}
function update(dt: time) { levitate_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 23 bước VM/khung, 0 lần cắt; cảnh thử dùng **21 giá trị script**
(trần 256 mỗi cảnh). Mỗi chữ cái 3 giá trị (chữ `y`; bóng `x`, `alpha`).
