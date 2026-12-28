# typo/slit-open 0.1.0

Chữ rất to (một chữ ngắn tràn gần kín tấm) chỉ lộ qua một khe dọc hẹp có hai mép sáng: khe trượt qua lại quét từng phần nét chữ
(người xem tò mò ghép chữ), rồi bung rộng hết cỡ, hai mép chạy ra hai bên và tắt, chữ hiện nguyên, đứng đọc, rồi khe khép lại về
giữa và lại quét. Cửa sổ cắt sống `clip_x`/`clip_w` của chữ; hai mép là hai `<div>` hẹp của cảnh.

**Khác gì gói gần nhất:** `typo/reading-lens`/`typo/s3d-stencil-window` làm sáng/giãn chữ đã hiện; ở gói này phần ngoài khe không tồn tại, khe mở ra mới có chữ.

## Dùng

Một `<text>` (không tách, phông to, hộp rộng cả tấm) cho `slitopen_add(e)`; hai `<div>` không con rộng 1–2 px, cao bằng hộp chữ,
màu sáng cho `slitopen_edges(trái, phải)`. `slitopen_setup(period, slit)` trong `init()`, `slitopen_step(dt)` trong `update()`.

## API

- `slitopen_add(e: el)`
- `slitopen_edges(l: el, r: el)`
- `slitopen_setup(period: time, slit: int)`
- `slitopen_step(dt: time)`

| Tham số (`slitopen_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 6000 | 3000..16000 | Chu kỳ (ms) |
| `slit` | 14 | 4..64 | Bề rộng khe (px) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-slit-open.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #030308"></div>
<div rect="0,2,192,60"><text id="big" class="k" style="font-family: be-vietnam; font-size: 50px; color: #ff5a28; text-align: center">SALE</text></div>
<div id="el" rect="0,2,1,60" style="background: #ffffff"></div>
<div id="er" rect="0,2,1,60" style="background: #ffffff"></div>
</scene>
<script>
import { slitopen_add, slitopen_edges, slitopen_setup, slitopen_step } from "typo/slit-open";
function init() {
  slitopen_add(#big);
  slitopen_edges(#el, #er);
  slitopen_setup(6000ms, 14);
}
function update(dt: time) { slitopen_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 7 bước VM/khung, 0 lần cắt; cảnh thử dùng **6 giá trị script**
(trần 256 mỗi cảnh). 6 giá trị (chữ `clip_x`, `clip_w`; mỗi mép `x`, `alpha`).
