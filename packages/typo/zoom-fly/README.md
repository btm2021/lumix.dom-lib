# typo/zoom-fly 0.1.0

Chữ bay từ xa tới: cảnh đặt sẵn cùng một chữ ở nhiều cỡ phông (TTF nướng lúc dịch, ví dụ 8, 12, 16, 22, 30, 34 px), cùng tâm; gói
chỉ bật một cỡ mỗi lúc từ nhỏ tới lớn, cỡ xa mờ hơn, nên chữ như lao từ chiều sâu ra trước mặt; tới cỡ lớn nhất vượt quá một bậc rồi
lùi về cỡ nghỉ (nảy), đứng đọc; cuối chu kỳ chữ lùi vào xa và tắt. Phóng to thật (không co giãn điểm ảnh) nên nét luôn sắc.

**Khác gì gói gần nhất:** Gói cũ không có thu phóng (card không co giãn chữ); gói này giả chiều sâu bằng các cỡ phông nướng sẵn và độ sáng theo khoảng cách.

## Dùng

K bản chữ cùng tâm (hộp như nhau, căn giữa), cỡ phông tăng dần, K = 3..10; bản cuối là "vượt quá" (lớn hơn cỡ nghỉ một chút), bản
kế cuối là cỡ nghỉ. `zoomfly_add(e)` từ nhỏ tới lớn, `zoomfly_setup(period, fly)` trong `init()`, `zoomfly_step(dt)` trong `update()`.
Với phông pixel chỉ có hai cỡ (`pixel8`, `pixel16`): dùng TTF cho hiệu ứng này. Mỗi cỡ TTF thêm một bộ glyph vào `.pdp`.

## API

- `zoomfly_add(e: el)`
- `zoomfly_setup(period: time, fly: time)`
- `zoomfly_step(dt: time)`

| Tham số (`zoomfly_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 5000 | 2500..16000 | Chu kỳ (ms) |
| `fly` | 700 | 200..3000 | Thời gian bay tới (ms) |

## Cần (`needs` trong lumix.json)

- không (chạy trên compiler và card hiện có)

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-zoom-fly.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #030308"></div>
<div rect="0,27,192,10"><text id="z0" class="c" style="font-family: be-vietnam; font-size: 8px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
<div rect="0,24,192,15"><text id="z1" class="c" style="font-family: be-vietnam; font-size: 12px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
<div rect="0,22,192,20"><text id="z2" class="c" style="font-family: be-vietnam; font-size: 16px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
<div rect="0,18,192,27"><text id="z3" class="c" style="font-family: be-vietnam; font-size: 21px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
<div rect="0,15,192,33"><text id="z4" class="c" style="font-family: be-vietnam; font-size: 26px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
<div rect="0,12,192,39"><text id="z5" class="c" style="font-family: be-vietnam; font-size: 30px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
<div rect="0,11,192,42"><text id="z6" class="c" style="font-family: be-vietnam; font-size: 33px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { zoomfly_add, zoomfly_setup, zoomfly_step } from "typo/zoom-fly";
function init() {
  zoomfly_add(#z0);
  zoomfly_add(#z1);
  zoomfly_add(#z2);
  zoomfly_add(#z3);
  zoomfly_add(#z4);
  zoomfly_add(#z5);
  zoomfly_add(#z6);
  zoomfly_setup(5000ms, 700ms);
}
function update(dt: time) { zoomfly_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 11 bước VM/khung, 0 lần cắt; cảnh thử dùng **7 giá trị script**
(trần 256 mỗi cảnh). Mỗi bản 1 giá trị (`alpha`).
