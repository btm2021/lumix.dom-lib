# typo/fill-slot 0.1.0

Vòng quay màu: ảnh lấp của chữ là các dải màu ngang xếp chồng (`stripes(180deg, ...)`, mỗi dải cao ≥ chữ); gói quay ảnh lấp dọc
qua chữ như cuộn máy đánh bạc: tăng tốc, chạy qua 1–2 vòng, hãm dần và dừng đúng trên dải kế tiếp, chữ một màu đứng đọc, rồi quay
tiếp. Lúc quay, chữ nhiều màu chạy sọc dọc. Hợp "quay số trúng thưởng", đổi chủ đề màu theo nhịp.

**Khác gì gói gần nhất:** `typo/rainbow`, `typo/hop-color` đổi màu cả chữ cái tức thời; gói này cuộn dải màu qua nét chữ với quán tính, dừng đúng dải.

## Dùng

Chữ có `fill="stripes(180deg, c1, c2, ...) WxH"` với `H = band × bands`. `fillslot_add(e)` (tối đa 32),
`fillslot_setup(band, bands, spin, rest)` trong `init()`, `fillslot_step(dt)` trong `update()`.

## API

- `fillslot_add(e: el)`
- `fillslot_setup(band: int, bands: int, spin: time, rest: time)`
- `fillslot_step(dt: time)`

| Tham số (`fillslot_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `band` | 40 | 4..512 | Cao mỗi dải màu (px) |
| `bands` | 6 | 2..32 | Số dải màu |
| `spin` | 2000 | 400..6000 | Thời gian quay (ms) |
| `rest` | 1800 | 300..20000 | Thời gian dừng (ms) |

## Cần (`needs` trong lumix.json)

- `text-fill`: thuộc tính `fill=` của chữ và `fill_x`/`fill_y` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-fill-slot.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #000000"></div>
<div rect="0,10,192,44"><text id="sl" class="k" fill="stripes(180deg, #ff3040, #ffc020, #30e060, #30b0ff, #c050ff, #ffffff) 16x240" style="font-family: be-vietnam; font-size: 34px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { fillslot_add, fillslot_setup, fillslot_step } from "typo/fill-slot";
function init() {
  fillslot_add(#sl);
  fillslot_setup(40, 6, 2000ms, 1800ms);
}
function update(dt: time) { fillslot_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 6 bước VM/khung, 0 lần cắt; cảnh thử dùng **1 giá trị script**
(trần 256 mỗi cảnh). Mỗi phần tử 1 giá trị (`fill_y`).
