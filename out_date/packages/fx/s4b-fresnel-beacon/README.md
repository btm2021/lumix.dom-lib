# fx/s4b-fresnel-beacon 0.1.0

Vòng thấu kính đèn biển đổi từng dải góc. Tâm sáng ổn định, mỗi tia chỉ đổi một phần vành.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 12340 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s4b-fresnel-beacon";
function init() { setup(cv.w, cv.h, 12340); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s4b-fresnel-beacon.dom`. Không cần mạng hay tài nguyên ngoài gói.
