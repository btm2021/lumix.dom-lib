# typo/fill-spotlight 0.1.0

Chữ hiện sẵn ở một màu trơn (dịu); một vệt sáng rộng chạy qua lại trên chữ và phần chữ dưới vệt sáng biến thành bức ảnh / dải màu
(`fill=`), như đèn rọi lên tấm bảng in ảnh. Bên trong vệt, ảnh trôi ngược chiều vệt cho cảm giác chiều sâu. Cuối mỗi lượt vệt sáng
bung ra phủ cả chữ (toàn chữ là ảnh), giữ, rồi thu lại. Bản chữ lấp ảnh dùng cửa sổ cắt sống `clip_x`/`clip_w`.

**Khác gì gói gần nhất:** `typo/slit-open` không có chữ ngoài khe; `typo/scan-bar` chỉ đổi màu; gói này đổi chất liệu (ảnh thật) trong vùng vệt, chữ trơn vẫn hiện bên ngoài.

## Dùng

Hai `<text>` cùng chữ, cùng hộp (không tách): dưới là chữ trơn (màu dịu), trên là chữ có `fill=`. `fillspotlight_add(e)` cho
bản trên, `fillspotlight_setup(period, beam)` trong `init()`, `fillspotlight_step(dt)` trong `update()`.

## API

- `fillspotlight_add(e: el)`
- `fillspotlight_setup(period: time, beam: int)`
- `fillspotlight_step(dt: time)`

| Tham số (`fillspotlight_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 6000 | 3000..20000 | Chu kỳ (ms) |
| `beam` | 36 | 8..120 | Bề rộng vệt sáng (px) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137
- `text-fill`: thuộc tính `fill=` của chữ và `fill_x`/`fill_y` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-fill-spotlight.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #000000"></div>
<div rect="0,10,192,44"><text id="plain" class="c" style="font-family: be-vietnam; font-size: 34px; color: #5a6478; text-align: center">GIẢM 50%</text></div>
<div rect="0,10,192,44"><text id="pic" class="k" fill="plasma(#ff2060, #ffb000, #ffff80, #20e0a0, #2060ff) 96x64" style="font-family: be-vietnam; font-size: 34px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { fillspotlight_add, fillspotlight_setup, fillspotlight_step } from "typo/fill-spotlight";
function init() {
  fillspotlight_add(#pic);
  fillspotlight_setup(6000ms, 36);
}
function update(dt: time) { fillspotlight_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 7 bước VM/khung, 0 lần cắt; cảnh thử dùng **3 giá trị script**
(trần 256 mỗi cảnh). 3 giá trị (`clip_x`, `clip_w`, `fill_x`).
