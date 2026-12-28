# typo/fill-pour 0.1.0

Rót nước vào chữ: chữ nằm sẵn ở màu "vỏ ly" tối, một bản chữ thứ hai được lấp bằng chất lỏng (`fill=`, dải màu dọc hay ảnh) dâng
lên từ đáy (cửa sổ cắt sống `clip_y` từng chữ cái), mặt nước gợn: mỗi chữ cái mực nước lệch nhau theo sóng sin chạy, chất lỏng
bên trong trôi nhẹ. Đầy ly thì sóng lặng, chữ đứng đọc; rồi nước rút xuống và rót lại. Hợp trà sữa, bia, nước mía, xăng dầu, điện…

**Khác gì gói gần nhất:** `typo/mask-rise` dời chữ lên khỏi khe; `typo/fill-drift` trôi ảnh trong chữ đã đầy; gói này dâng mức chất lỏng có mặt sóng trong chữ đứng yên.

## Dùng

Hai lớp chữ cùng chữ, cùng hộp: dưới là chữ thường màu tối (vỏ, không cần script), trên là chữ `text-split: char` có `fill=`.
Gọi `fillpour_add(e)` cho từng mảnh của lớp trên (tối đa 32), `fillpour_setup(period, slosh, flow)` trong `init()`,
`fillpour_step(dt)` trong `update()`.

## API

- `fillpour_add(e: el)`
- `fillpour_setup(period: time, slosh: int, flow: int)`
- `fillpour_step(dt: time)`

| Tham số (`fillpour_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 7000 | 3000..20000 | Chu kỳ (ms) |
| `slosh` | 2 | 0..6 | Sóng mặt nước (px) |
| `flow` | 10 | 0..60 | Dòng chảy trong chất lỏng (px/giây) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137
- `text-fill`: thuộc tính `fill=` của chữ và `fill_x`/`fill_y` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-fill-pour.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #000000"></div>
<div rect="0,10,192,44"><text id="shell" class="c" style="font-family: be-vietnam; font-size: 34px; color: #26303c; text-align: center; text-split: char">GIẢM 50%</text></div>
<div rect="0,10,192,44"><text id="liq" class="k" fill="linear-gradient(180deg, #40e0ff, #1060ff, #40e0ff) 64x16" style="font-family: be-vietnam; font-size: 34px; color: #ffffff; text-align: center; text-split: char">GIẢM 50%</text></div>
</scene>
<script>
import { fillpour_add, fillpour_setup, fillpour_step } from "typo/fill-pour";
function init() {
  for (e, i in all(".k")) { fillpour_add(e); }
  fillpour_setup(7000ms, 2, 10);
}
function update(dt: time) { fillpour_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 40 bước VM/khung, 0 lần cắt; cảnh thử dùng **14 giá trị script**
(trần 256 mỗi cảnh). Mỗi chữ cái 2 giá trị (`clip_y`, `fill_x`).
