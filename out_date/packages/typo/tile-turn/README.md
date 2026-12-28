# typo/tile-turn 0.1.0

Lật ô chữ quanh trục dọc: từng chữ cái hẹp dần về đường giữa (cửa sổ cắt sống `clip_x`/`clip_w` thu từ hai mép, như một tấm thẻ
quay nghiêng), tối đi khi đứng cạnh, rồi mở rộng ra ở mặt sau màu khác; làn sóng lật chạy từ trái sang phải. Giữ mặt sau, rồi lật
về mặt trước. Hai màu mặt trước/sau là tham số; chữ luôn đọc được trừ lúc từng chữ đang lật.

**Khác gì gói gần nhất:** `typo/flap-board`, `typo/s3a-elevator-flaps` đổi chữ kiểu bảng lật bằng vị trí/màu; gói này thu hẹp thật bề rộng chữ cái (cắt từ hai mép) như tấm thẻ xoay 3D, có tối dần khi đứng cạnh.

## Dùng

`text-split: char` (mọi phông) cho `tileturn_add(e)` theo thứ tự đọc (tối đa 32), `tileturn_setup(front, back, period, turn)` trong
`init()`, `tileturn_step(dt)` trong `update()`. Màu chữ trong cảnh nên bằng `front`.

## API

- `tileturn_add(e: el)`
- `tileturn_setup(front: color, back: color, period: time, turn: time)`
- `tileturn_step(dt: time)`

| Tham số (`tileturn_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `front` | #ffffff | color | Màu mặt trước |
| `back` | #ff3a6a | color | Màu mặt sau |
| `period` | 6000 | 2500..20000 | Chu kỳ (ms, hai lần lật) |
| `turn` | 420 | 150..2000 | Thời gian lật một chữ (ms) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-tile-turn.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #06060c"></div>
<div rect="0,13,192,39"><text id="tt" class="k" style="font-family: be-vietnam; font-size: 30px; color: #ffffff; text-align: center; text-split: char">GIẢM 50%</text></div>
</scene>
<script>
import { tileturn_add, tileturn_setup, tileturn_step } from "typo/tile-turn";
function init() {
  for (e, i in all(".k")) { tileturn_add(e); }
  tileturn_setup(#ffffff, #ff3a6a, 6000ms, 420ms);
}
function update(dt: time) { tileturn_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 33 bước VM/khung, 0 lần cắt; cảnh thử dùng **21 giá trị script**
(trần 256 mỗi cảnh). Mỗi chữ cái 3 giá trị (`clip_x`, `clip_w`, `color`).
