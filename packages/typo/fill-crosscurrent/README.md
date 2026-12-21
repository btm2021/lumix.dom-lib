# typo/fill-crosscurrent 0.1.0

Hai lớp ảnh chạy ngược chiều trong cùng một chữ: bản dưới lấp một chất liệu, bản trên lấp chất liệu khác, trong suốt một nửa;
hai ảnh trượt ngược chiều nhau nên trong lòng chữ hiện vân dệt / vân moiré đổi liên tục (sọc chéo đỏ đan sọc chéo xanh, sóng đan
sóng). Chữ đứng yên, viền chữ luôn rõ vì cả hai lớp trùng nét.

**Khác gì gói gần nhất:** `typo/fill-flow` chỉ một lớp chảy một chiều; gói này chồng hai lớp ngược chiều tạo vân giao thoa.

## Dùng

Hai `<text>` cùng chữ, cùng hộp (không tách), mỗi bản một `fill=` khác (nên cùng cỡ ảnh, vuông `tile`): `fillcrosscurrent_add(dưới)`
rồi `fillcrosscurrent_add(trên)`. `fillcrosscurrent_setup(speed, mix, tile)` trong `init()`, `fillcrosscurrent_step(dt)` trong `update()`.

## API

- `fillcrosscurrent_add(e: el)`
- `fillcrosscurrent_setup(speed: int, opacity: int, tile: int)`
- `fillcrosscurrent_step(dt: time)`

| Tham số (`fillcrosscurrent_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `speed` | 14 | 1..80 | Tốc độ (px/giây) |
| `mix` | 120 | 30..220 | Độ đậm lớp trên (0..255) |
| `tile` | 24 | 1..512 | Cỡ ảnh lấp (px, vuông) |

## Cần (`needs` trong lumix.json)

- `text-fill`: thuộc tính `fill=` của chữ và `fill_x`/`fill_y` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-fill-crosscurrent.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #000000"></div>
<div rect="0,10,192,44"><text id="ca" class="k" fill="stripes(45deg, #ff2a60, #ffd040) 24x24" style="font-family: be-vietnam; font-size: 34px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
<div rect="0,10,192,44"><text id="cb" class="k" fill="stripes(135deg, #20d0ff, #2020a0) 24x24" style="font-family: be-vietnam; font-size: 34px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { fillcrosscurrent_add, fillcrosscurrent_setup, fillcrosscurrent_step } from "typo/fill-crosscurrent";
function init() {
  fillcrosscurrent_add(#ca);
  fillcrosscurrent_add(#cb);
  fillcrosscurrent_setup(14, 120, 24);
}
function update(dt: time) { fillcrosscurrent_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 0 bước VM/khung, 0 lần cắt; cảnh thử dùng **6 giá trị script**
(trần 256 mỗi cảnh). 6 giá trị (mỗi bản `fill_x`, `fill_y`, `alpha`: compiler không phân biệt hai bản qua tay nắm `el`, nên cả hai nhận đủ ba ô).
