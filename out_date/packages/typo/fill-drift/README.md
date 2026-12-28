# typo/fill-drift 0.1.0

Lòng chữ là cửa sổ nhìn vào một bức ảnh (hoặc dải màu, plasma) do cảnh gắn bằng thuộc tính `fill=` của chữ; gói cho bức ảnh
trôi chậm trong lòng chữ theo một đường cong khép kín (hình số 8 / elip), kiểu Ken Burns của phim tài liệu. Chữ đứng yên, luôn
đọc được; chỉ "chất liệu" bên trong chuyển động. Ảnh thật (biển, món ăn, vải, lửa…) trong chữ to, phông đậm là đẹp nhất.

**Khác gì gói gần nhất:** `typo/gradient-flow`, `typo/rainbow` đổi màu cả chữ cái (một màu mỗi chữ); gói này trượt cả một bức ảnh/dải màu từng điểm ảnh bên trong nét chữ (`fill_x`, `fill_y`).

## Dùng

Chữ có `fill="..."` (xem mục **Chữ lồng ảnh** của README kho): `assets/ten WxH` (ảnh RGB phẳng như `<img>`), hoặc dải màu sinh lúc
dịch `linear-gradient(90deg, #..., #...) WxH`, `stripes(...)`, `plasma(...)`, `dots(...)`. Tách chữ hay không đều được (các mảnh
`text-split` cùng nhìn một bức ảnh liền). Gọi `filldrift_add(e)` cho từng phần tử (tối đa 32), `filldrift_setup(period, ax, ay)`
trong `init()`, `filldrift_step(dt)` trong `update()`. Ảnh lặp (tile) theo cỡ của nó: biên độ nên nhỏ hơn nửa ảnh nếu ảnh không lặp liền.

## API

- `filldrift_add(e: el)`
- `filldrift_setup(period: time, amp_x: int, amp_y: int)`
- `filldrift_step(dt: time)`

| Tham số (`filldrift_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 9000 | 2000..60000 | Chu kỳ một vòng trôi (ms) |
| `ax` | 24 | 0..200 | Biên độ ngang (px) |
| `ay` | 10 | 0..200 | Biên độ dọc (px) |

## Cần (`needs` trong lumix.json)

- `text-fill`: thuộc tính `fill=` của chữ và `fill_x`/`fill_y` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-fill-drift.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #000000"></div>
<div rect="0,10,192,44"><text id="fd" class="k" fill="plasma(#1a0a40, #6020c0, #ff40a0, #ffd060, #ff40a0, #6020c0) 96x64" style="font-family: be-vietnam; font-size: 34px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { filldrift_add, filldrift_setup, filldrift_step } from "typo/fill-drift";
function init() {
  filldrift_add(#fd);
  filldrift_setup(9000ms, 24, 10);
}
function update(dt: time) { filldrift_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 5 bước VM/khung, 0 lần cắt; cảnh thử dùng **2 giá trị script**
(trần 256 mỗi cảnh). Mỗi phần tử 2 giá trị (`fill_x`, `fill_y`); tách chữ thì nhân với số chữ cái, không tách thì 2.
