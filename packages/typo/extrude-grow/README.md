# typo/extrude-grow 0.1.0

Chữ khối 3D: mặt chữ (bản trên cùng) nhô lên khỏi tấm trong khi một khối đùn mọc dần ra phía sau theo đường chéo; mặt bên tô dải
màu từ sáng (sát mặt chữ) tới tối (xa), nên chữ có bề dày thật. Mọc ra có nảy nhẹ, giữ, rồi lún về phẳng. Làm bằng N bản chữ xếp
lớp (bản xa vẽ trước), script dời từng bản và đổi màu; chạy trên card hiện có, mọi phông.

**Khác gì gói gần nhất:** `typo/orbit-shadow`, `typo/anaglyph` có một bản nền lệch; gói này dựng cả khối đùn liền nhiều lớp (bề dày tô dải màu) và cho nó mọc/lún.

## Dùng

Trong cảnh: K bản chữ màu bất kỳ (K = 3..12, càng nhiều càng liền khối; mỗi bản lệch 1 px) đặt **trước** mặt chữ, cùng hộp; rồi mặt
chữ. `extrudegrow_add(e)` cho các bản theo thứ tự trong cảnh (xa → gần), `extrudegrow_face(mặt)`, `extrudegrow_setup(side, deep,
dir, period)` trong `init()`, `extrudegrow_step(dt)` trong `update()`. Hộp `<div>` của chữ chừa chỗ cho khối (K px mỗi chiều).

## API

- `extrudegrow_add(e: el)`
- `extrudegrow_face(e: el)`
- `extrudegrow_setup(side: color, deep: color, dir: int, period: time)`
- `extrudegrow_step(dt: time)`

| Tham số (`extrudegrow_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `side` | #c03000 | color | Màu mặt bên (gần) |
| `deep` | #200400 | color | Màu mặt bên (xa) |
| `dir` | xuống trái | xuống phải|xuống trái|lên phải|lên trái | Hướng đùn |
| `period` | 5200 | 2500..16000 | Chu kỳ (ms) |

## Cần (`needs` trong lumix.json)

- không (chạy trên compiler và card hiện có)

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-extrude-grow.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #06080c"></div>
<div rect="0,7,192,51"><text id="d0" class="c" style="font-family: be-vietnam; font-size: 30px; color: #c03000; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="d1" class="c" style="font-family: be-vietnam; font-size: 30px; color: #c03000; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="d2" class="c" style="font-family: be-vietnam; font-size: 30px; color: #c03000; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="d3" class="c" style="font-family: be-vietnam; font-size: 30px; color: #c03000; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="d4" class="c" style="font-family: be-vietnam; font-size: 30px; color: #c03000; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="d5" class="c" style="font-family: be-vietnam; font-size: 30px; color: #c03000; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="d6" class="c" style="font-family: be-vietnam; font-size: 30px; color: #c03000; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="d7" class="c" style="font-family: be-vietnam; font-size: 30px; color: #c03000; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="face" class="k" style="font-family: be-vietnam; font-size: 30px; color: #ffd84a; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { extrudegrow_add, extrudegrow_face, extrudegrow_setup, extrudegrow_step } from "typo/extrude-grow";
function init() {
  extrudegrow_add(#d0);
  extrudegrow_add(#d1);
  extrudegrow_add(#d2);
  extrudegrow_add(#d3);
  extrudegrow_add(#d4);
  extrudegrow_add(#d5);
  extrudegrow_add(#d6);
  extrudegrow_add(#d7);
  extrudegrow_face(#face);
  extrudegrow_setup(#c03000, #200400, 0, 5200ms);
}
function update(dt: time) { extrudegrow_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 38 bước VM/khung, 0 lần cắt; cảnh thử dùng **26 giá trị script**
(trần 256 mỗi cảnh). Mỗi bản 3 giá trị (`x`, `y`, `color`), mặt chữ 2 (`x`, `y`): 8 bản = 26.
