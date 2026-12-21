# typo/bulb-chase 0.1.0

Chữ bóng đèn kiểu biển rạp hát, sòng bài: lòng chữ là lưới bóng đèn (`fill="dots(3px, vàng, vàng, đỏ)"`: bóng 2 px, khe tối 1 px,
màu xoay theo cột); gói dịch ảnh lấp từng bước một bóng nên màu chạy như dây đèn nháy đuổi. Chạy vài giây, rồi dừng và cả chữ sáng
đều một nhịp (bóng sáng màu chính), rồi chạy ngược lại. Nhìn xa vẫn ra chữ vì khe chỉ 1 px; cần chữ to (≥ 24 px, phông đậm): với phông pixel nhỏ lưới bóng làm nát nét.

**Khác gì gói gần nhất:** `border/sparkle-edge`, `typo/twinkle` chớp ngẫu nhiên từng chữ; gói này vẽ chữ thành lưới bóng đèn (ảnh lấp dots) và cho màu chạy đuổi theo bước bóng.

## Dùng

Chữ có `fill="dots(Npx, c1, c2, ...) WxH"` (W chia hết cho N × số màu); `bulbchase_add(e)` (tối đa 32), `bulbchase_setup(cell,
cycle, tick, run)` với `cell` = N, `cycle` = số màu trong dots, trong `init()`, `bulbchase_step(dt)` trong `update()`.

## API

- `bulbchase_add(e: el)`
- `bulbchase_setup(cell: int, cycle: int, tick: time, run: time)`
- `bulbchase_step(dt: time)`

| Tham số (`bulbchase_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `cell` | 3 | 2..16 | Bước bóng đèn (px, như dots(Npx)) |
| `cycle` | 3 | 1..16 | Số màu xoay vòng (như dots) |
| `tick` | 120 | 40..1000 | Nhịp chạy (ms) |
| `run` | 3000 | 500..20000 | Thời gian chạy trước khi nghỉ (ms) |

## Cần (`needs` trong lumix.json)

- `text-fill`: thuộc tính `fill=` của chữ và `fill_x`/`fill_y` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-bulb-chase.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #000000"></div>
<div rect="0,10,192,44"><text id="bu" class="k" fill="dots(3px, #ffd040, #ffd040, #ff4020) 24x24" style="font-family: be-vietnam; font-size: 34px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { bulbchase_add, bulbchase_setup, bulbchase_step } from "typo/bulb-chase";
function init() {
  bulbchase_add(#bu);
  bulbchase_setup(3, 3, 120ms, 3000ms);
}
function update(dt: time) { bulbchase_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 1 bước VM/khung, 0 lần cắt; cảnh thử dùng **1 giá trị script**
(trần 256 mỗi cảnh). Mỗi phần tử 1 giá trị (`fill_x`).
