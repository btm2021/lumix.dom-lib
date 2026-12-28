# typo/roll-flip 0.1.0

Lật chữ quanh trục ngang: từng chữ cái dẹt dần về đường ngang giữa (cửa sổ cắt sống `clip_y`/`clip_h` thu từ đỉnh và chân, như
một lá chớp quay), tối đi khi nằm ngang, rồi mở ra ở mặt sau màu khác; làn sóng lật chạy từ trái sang phải như hàng lá sách xoay
theo gió. Giữ, rồi lật về. Cặp với `typo/tile-turn` (trục dọc) cho hai kiểu lật trong cùng một mẫu.

**Khác gì gói gần nhất:** `typo/tile-turn` lật quanh trục dọc (cắt bề rộng); gói này lật quanh trục ngang (cắt bề cao về đường giữa), hợp chữ ngắn, cao; `typo/flap-board` dùng vị trí/màu, không cắt chữ.

## Dùng

`text-split: char` (mọi phông) cho `rollflip_add(e)` theo thứ tự đọc (tối đa 32), `rollflip_setup(front, back, period, turn)` trong
`init()`, `rollflip_step(dt)` trong `update()`. Màu chữ trong cảnh nên bằng `front`.

## API

- `rollflip_add(e: el)`
- `rollflip_setup(front: color, back: color, period: time, turn: time)`
- `rollflip_step(dt: time)`

| Tham số (`rollflip_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `front` | #ffffff | color | Màu mặt trước |
| `back` | #30d0ff | color | Màu mặt sau |
| `period` | 6000 | 2500..20000 | Chu kỳ (ms, hai lần lật) |
| `turn` | 420 | 150..2000 | Thời gian lật một chữ (ms) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-roll-flip.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #06060c"></div>
<div rect="0,13,192,39"><text id="rf" class="k" style="font-family: be-vietnam; font-size: 30px; color: #ffffff; text-align: center; text-split: char">GIẢM 50%</text></div>
</scene>
<script>
import { rollflip_add, rollflip_setup, rollflip_step } from "typo/roll-flip";
function init() {
  for (e, i in all(".k")) { rollflip_add(e); }
  rollflip_setup(#ffffff, #30d0ff, 6000ms, 420ms);
}
function update(dt: time) { rollflip_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 33 bước VM/khung, 0 lần cắt; cảnh thử dùng **21 giá trị script**
(trần 256 mỗi cảnh). Mỗi chữ cái 3 giá trị (`clip_y`, `clip_h`, `color`).
