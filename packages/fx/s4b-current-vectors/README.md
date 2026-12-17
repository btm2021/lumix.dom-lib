# fx/s4b-current-vectors 0.1.0

Lưới các mũi tên đổi từng hướng theo trường dòng giả lập. Mũi chạy bằng góc khác nhau từng hàng, không phải dữ liệu biển.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 14400 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s4b-current-vectors";
function init() { setup(cv.w, cv.h, 14400); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s4b-current-vectors.dom`. Không cần mạng hay tài nguyên ngoài gói.
