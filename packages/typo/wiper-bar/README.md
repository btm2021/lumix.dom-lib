# typo/wiper-bar 0.1.0

Một thanh sáng (phần tử chữ nhật của cảnh) quét ngang qua tấm: phía sau thanh, chữ đã hiện đủ (cửa sổ cắt `clip_w` bám theo
thanh), phía trước chưa có gì; như lau kính thấy chữ. Chữ đứng đọc, rồi thanh quét lượt thứ hai và lau sạch chữ (`clip_x` bám
theo thanh). Một vệt sáng mờ rộng hơn (tuỳ chọn) chạy cùng thanh làm quầng.

**Khác gì gói gần nhất:** `typo/scan-bar` quét một vệt sáng phía sau chữ đã hiện sẵn; gói này dùng thanh quét làm mép cắt: chữ chỉ tồn tại phía sau thanh.

## Dùng

Một `<text>` (không tách, hộp rộng cả vùng quét) cho `wiperbar_add(e)`; một `<div>` không con hẹp (2–4 px, cao bằng chữ, màu
sáng) cho `wiperbar_bar(e)`; tuỳ chọn một `<div>` rộng hơn, màu tối hơn, đặt dưới thanh, cho `wiperbar_glow(e)`. Hai thanh đặt ở
mép trái hộp chữ. `wiperbar_setup(period, sweep)` trong `init()`, `wiperbar_step(dt)` trong `update()`.

## API

- `wiperbar_add(e: el)`
- `wiperbar_bar(e: el)`
- `wiperbar_glow(e: el)`
- `wiperbar_setup(period: time, sweep: time)`
- `wiperbar_step(dt: time)`

| Tham số (`wiperbar_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 5200 | 2500..16000 | Chu kỳ (ms) |
| `sweep` | 900 | 300..4000 | Thời gian một lượt quét (ms) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-wiper-bar.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #020408"></div>
<div rect="0,18,192,29"><text id="tw" class="k" style="font-family: be-vietnam; font-size: 23px; color: #ffe070; text-align: center">KHAI TRƯƠNG</text></div>
<div id="glow" rect="0,16,12,33" style="background: #205060"></div>
<div id="bar" rect="0,16,3,33" style="background: #e0ffff"></div>
</scene>
<script>
import { wiperbar_add, wiperbar_bar, wiperbar_glow, wiperbar_setup, wiperbar_step } from "typo/wiper-bar";
function init() {
  wiperbar_add(#tw);
  wiperbar_bar(#bar);
  wiperbar_glow(#glow);
  wiperbar_setup(5200ms, 900ms);
}
function update(dt: time) { wiperbar_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 5 bước VM/khung, 0 lần cắt; cảnh thử dùng **6 giá trị script**
(trần 256 mỗi cảnh). 6 giá trị (chữ `clip_x`, `clip_w`; thanh và quầng `x`, `alpha`).
