# typo/viewfinder 0.1.0

Khung ngắm máy ảnh: bốn đường viền mảnh bung ra từ một điểm ở tâm chữ thành hình chữ nhật, cửa sổ bên trong (cửa sổ cắt sống
của chữ, cả hai chiều) lớn dần nên chữ lộ từ giữa ra; khung nháy hai nhịp như lấy nét rồi tan, chữ đứng đọc; cuối chu kỳ khung hiện
lại và thu về tâm, nuốt chữ. Khung là bốn `<div>` mảnh, script đổi cả `x`, `y`, `w`, `h` của chúng (rect lái được `w`/`h`).

**Khác gì gói gần nhất:** `border/*` vẽ viền cố định quanh tấm; các gói chữ cũ không đổi kích thước được. Gói này co giãn khung và cửa sổ chữ theo cả hai chiều cùng lúc.

## Dùng

Một `<text>` (không tách) cho `viewfinder_add(e)`; bốn `<div>` không con dày 1 px cho `viewfinder_frame(trên, dưới, trái,
phải)`: hai đường ngang dài ít nhất bằng hộp chữ + 2·gap + 1, hai đường dọc cao ít nhất bằng hộp + 2·gap + 1 (script chỉ cắt
ngắn và dời chúng; `w`/`h` của rect là cửa sổ cắt, không kéo dài được hình). `viewfinder_setup(period, gap)` trong `init()`, `viewfinder_step(dt)` trong
`update()`. Cửa sổ lớn nhất là hộp chữ; khung nằm ngoài cửa sổ `gap` điểm ảnh.

## API

- `viewfinder_add(e: el)`
- `viewfinder_frame(top: el, bottom: el, left: el, right: el)`
- `viewfinder_setup(period: time, gap: int)`
- `viewfinder_step(dt: time)`

| Tham số (`viewfinder_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 6000 | 3000..16000 | Chu kỳ (ms) |
| `gap` | 3 | 0..12 | Khoảng hở khung quanh chữ (px) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-viewfinder.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #04060a"></div>
<div rect="8,17,176,29"><text id="vt" class="k" style="font-family: be-vietnam; font-size: 23px; color: #ffffff; text-align: center">KHAI TRƯƠNG</text></div>
<div id="ft" rect="4,13,185,1" style="background: #ff3048"></div>
<div id="fb" rect="4,13,185,1" style="background: #ff3048"></div>
<div id="fl" rect="4,13,1,38" style="background: #ff3048"></div>
<div id="fr" rect="4,13,1,38" style="background: #ff3048"></div>
</scene>
<script>
import { viewfinder_add, viewfinder_frame, viewfinder_setup, viewfinder_step } from "typo/viewfinder";
function init() {
  viewfinder_add(#vt);
  viewfinder_frame(#ft, #fb, #fl, #fr);
  viewfinder_setup(6000ms, 3);
}
function update(dt: time) { viewfinder_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 10 bước VM/khung, 0 lần cắt; cảnh thử dùng **24 giá trị script**
(trần 256 mỗi cảnh). 24 giá trị (chữ 4 cạnh cắt; mỗi đường khung `x`, `y`, `w`, `h`, `alpha`).
