# typo/extrude-orbit 0.1.0

Chữ khối 3D nhìn từ một máy quay đi vòng tròn chậm: khối đùn phía sau chữ xoay quanh (hướng đùn quay đủ 360°), mặt bên sáng lên
khi quay về phía nguồn sáng (trên trái) và tối đi khi khuất, sát mặt chữ sáng hơn phía xa. Chữ mặt trước đứng yên, luôn đọc được;
chỉ khối và ánh sáng chuyển động. Chạy liên tục, không có lúc nghỉ.

**Khác gì gói gần nhất:** `typo/extrude-grow` cho khối mọc/lún theo một hướng cố định; gói này giữ bề dày và quay hướng khối + đổi sáng tối theo góc (máy quay đi vòng).

## Dùng

Như `typo/extrude-grow`: K bản chữ (K ≥ `depth`) đặt trước mặt chữ, cùng hộp; `extrudeorbit_add(e)` theo thứ tự trong cảnh,
`extrudeorbit_face(mặt)`, `extrudeorbit_setup(side, shade, period, depth)` trong `init()`, `extrudeorbit_step(dt)` trong `update()`.
Hộp `<div>` chừa `depth` px mỗi phía.

## API

- `extrudeorbit_add(e: el)`
- `extrudeorbit_face(e: el)`
- `extrudeorbit_setup(side: color, shade: color, period: time, depth: int)`
- `extrudeorbit_step(dt: time)`

| Tham số (`extrudeorbit_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `side` | #2a80ff | color | Màu mặt bên khi đón sáng |
| `shade` | #06103a | color | Màu mặt bên khi khuất sáng |
| `period` | 8000 | 3000..30000 | Một vòng quay (ms) |
| `depth` | 6 | 2..12 | Bề dày (px, ≤ số bản) |

## Cần (`needs` trong lumix.json)

- không (chạy trên compiler và card hiện có)

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-extrude-orbit.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #040408"></div>
<div rect="0,7,192,51"><text id="d0" class="c" style="font-family: be-vietnam; font-size: 30px; color: #2a80ff; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="d1" class="c" style="font-family: be-vietnam; font-size: 30px; color: #2a80ff; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="d2" class="c" style="font-family: be-vietnam; font-size: 30px; color: #2a80ff; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="d3" class="c" style="font-family: be-vietnam; font-size: 30px; color: #2a80ff; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="d4" class="c" style="font-family: be-vietnam; font-size: 30px; color: #2a80ff; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="d5" class="c" style="font-family: be-vietnam; font-size: 30px; color: #2a80ff; text-align: center">GIẢM 50%</text></div>
<div rect="0,7,192,51"><text id="face" class="k" style="font-family: be-vietnam; font-size: 30px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { extrudeorbit_add, extrudeorbit_face, extrudeorbit_setup, extrudeorbit_step } from "typo/extrude-orbit";
function init() {
  extrudeorbit_add(#d0);
  extrudeorbit_add(#d1);
  extrudeorbit_add(#d2);
  extrudeorbit_add(#d3);
  extrudeorbit_add(#d4);
  extrudeorbit_add(#d5);
  extrudeorbit_face(#face);
  extrudeorbit_setup(#2a80ff, #06103a, 8000ms, 6);
}
function update(dt: time) { extrudeorbit_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 29 bước VM/khung, 0 lần cắt; cảnh thử dùng **18 giá trị script**
(trần 256 mỗi cảnh). Mỗi bản 3 giá trị (`x`, `y`, `color`): 8 bản = 24.
