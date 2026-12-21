# typo/split-shift 0.1.0

Một chữ bị cắt ngang làm hai nửa: nửa trên trượt vào từ bên phải, nửa dưới từ bên trái, khớp nhau thành chữ nguyên (đọc được),
giữa chừng giật lệch nhau hai nhịp rồi khớp lại, cuối chu kỳ hai nửa rời đi về hai phía ngược nhau. Hai bản chữ giống hệt nhau,
mỗi bản cắt một nửa bằng cửa sổ cắt sống (`clip_h` / `clip_y`).

**Khác gì gói gần nhất:** `typo/split-reveal` trượt nửa trái và nửa phải (cắt dọc, theo nhóm chữ cái); gói này cắt ngang qua giữa nét chữ, hai nửa trên/dưới lệch nhau như vết chém.

## Dùng

Hai phần tử `<text>` cùng chữ, cùng hộp (không tách): `splitshift_add(top)` rồi `splitshift_add(bottom)`; có thể cho hai nửa
khác màu. `splitshift_setup(period, cut, jolt)` trong `init()`, `splitshift_step(dt)` trong `update()`. Hộp chữ rộng cả tấm để
hai nửa trượt vào từ mép.

## API

- `splitshift_add(e: el)`
- `splitshift_setup(period: time, cut: int, jolt: int)`
- `splitshift_step(dt: time)`

| Tham số (`splitshift_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 5600 | 3000..16000 | Chu kỳ (ms) |
| `cut` | 50 | 20..80 | Đường cắt (% chiều cao) |
| `jolt` | 4 | 0..12 | Độ lệch khi giật (px) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-split-shift.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #05050a"></div>
<div rect="0,18,192,29"><text id="ta" class="k" style="font-family: be-vietnam; font-size: 23px; color: #ffffff; text-align: center">KHAI TRƯƠNG</text></div>
<div rect="0,18,192,29"><text id="tb" class="k" style="font-family: be-vietnam; font-size: 23px; color: #ff3050; text-align: center">KHAI TRƯƠNG</text></div>
</scene>
<script>
import { splitshift_add, splitshift_setup, splitshift_step } from "typo/split-shift";
function init() {
  splitshift_add(#ta);
  splitshift_add(#tb);
  splitshift_setup(5600ms, 50, 4);
}
function update(dt: time) { splitshift_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 5 bước VM/khung, 0 lần cắt; cảnh thử dùng **6 giá trị script**
(trần 256 mỗi cảnh). 6 giá trị (mỗi bản `x`, `clip_y`, `clip_h`: hai bản đi qua cùng một mảng `el`).
