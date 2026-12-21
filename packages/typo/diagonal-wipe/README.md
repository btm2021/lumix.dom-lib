# typo/diagonal-wipe 0.1.0

Một đường quét xiên chạy từ trái sang phải dựng chữ lên từ chân theo từng bậc điểm ảnh: chữ cái ở sau đường quét đã đầy, chữ
ở ngay mép đang mọc dở, mép mọc sáng trắng rồi nguội về màu chữ. Giữ chữ đọc được, rồi đường quét thứ hai xoá chữ từ đỉnh xuống
cũng theo đường xiên. Dùng cửa sổ cắt sống `clip_y` của từng chữ cái nên mép cắt sắc, không mờ.

**Khác gì gói gần nhất:** `typo/stair-run` dời chân chữ thành bậc thang (vị trí); gói này cắt lộ chữ theo đường xiên bằng `clip_y`, chữ không dời.

## Dùng

`text-split: char` (mọi phông) hoặc mỗi chữ cái một `<text>`. `diagonalwipe_add(e)` theo thứ tự đọc (tối đa 32),
`diagonalwipe_setup(base, period, slope, step)` trong `init()`, `diagonalwipe_step(dt)` trong `update()`. Màu chữ trong cảnh
nên bằng `base`.

## API

- `diagonalwipe_add(e: el)`
- `diagonalwipe_setup(basec: color, period: time, slope: int, step: int)`
- `diagonalwipe_step(dt: time)`

| Tham số (`diagonalwipe_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `base` | #30d0ff | color | Màu chữ |
| `period` | 5000 | 2500..16000 | Chu kỳ (ms) |
| `slope` | 4 | 1..8 | Độ nghiêng (số chữ cái của dải chéo) |
| `step` | 3 | 1..8 | Bậc thang (px) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-diagonal-wipe.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #04060a"></div>
<div rect="0,18,192,29"><text id="h" class="k" style="font-family: be-vietnam; font-size: 23px; color: #30d0ff; text-align: center; text-split: char">KHAI TRƯƠNG</text></div>
</scene>
<script>
import { diagonalwipe_add, diagonalwipe_setup, diagonalwipe_step } from "typo/diagonal-wipe";
function init() {
  for (e, i in all(".k")) { diagonalwipe_add(e); }
  diagonalwipe_setup(#30d0ff, 5000ms, 4, 3);
}
function update(dt: time) { diagonalwipe_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 61 bước VM/khung, 0 lần cắt; cảnh thử dùng **20 giá trị script**
(trần 256 mỗi cảnh). Mỗi chữ 2 giá trị (`clip_y`, `color`).
