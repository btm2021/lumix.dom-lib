# fx/drum-spin 0.1.0

Các chấm sáng xoay quanh một tâm: nằm yên một lúc, tăng tốc dần (ease-in bậc ba) tới một vòng mỗi 1200 ms, giữ tốc độ, rồi giảm tốc dừng hẳn. Mỗi chấm kéo hai chấm đuôi trễ thời gian (55 ms và 110 ms) nên đuôi dài ra khi quay nhanh và gộp lại khi dừng. Chấm là các phần tử `div` do cảnh đặt (màu theo bảng màu của cảnh), gói chỉ dời `x`, `y`. Toàn bộ dòng thời gian lặp mỗi 30000 ms.

## API

- `drumspin_add(e: el)`: đăng ký từng phần tử, mỗi chấm ba phần tử theo thứ tự đầu, đuôi gần, đuôi xa
- `drumspin_setup(cxv: int, cyv: int, r: int, half: int, startms: time, accelms: time, holdms: time, decelms: time)`
- `drumspin_step(dt: time)`

Tham số (lumix.json): `cxv`, `cyv` tâm quỹ đạo; `r` 4..80 (20) bán kính; `half` nửa cỡ chấm (1); `startms` lúc bắt đầu quay (1000); `accelms` 200..20000 (4000) tăng tốc; `holdms` 0..28000 (12000) giữ tốc độ; `decelms` 200..10000 (1000) giảm tốc dừng. Tối đa 16 chấm (48 phần tử).

## Ví dụ

```
<div id="a0" rect="95,11,3,3" style="background: #40e0ff"></div>
<div id="a1" rect="95,11,3,3" style="background: #40e0ff; opacity: 0.55"></div>
<div id="a2" rect="95,11,3,3" style="background: #40e0ff; opacity: 0.25"></div>
<script>
import { drumspin_add, drumspin_setup, drumspin_step } from "fx/drum-spin";
function init() { drumspin_add(#a0); drumspin_add(#a1); drumspin_add(#a2); drumspin_setup(96, 32, 20, 1, 1000ms, 4000ms, 12000ms, 1000ms); }
function update(dt: time) { drumspin_step(dt); }
</script>
```

Dùng nhiều chấm (8 chấm là đẹp): đăng ký lần lượt đầu, đuôi gần, đuôi xa của từng chấm. Chấm đầu đặt sau cùng trong cảnh nếu muốn nó nằm trên đuôi.

## Card

Chạy trên card (script VM .dpv): mỗi khung tính ba góc rồi sin/cos cho từng phần tử; không canvas, không phông. Mỗi phần tử chiếm hai khe giá trị (x, y). Cảnh thử: packages/TESTS/scenes/fx-drum-spin.dom.
