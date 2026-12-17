# fx/s4b-fix-by-crossing 0.1.0

Hai phương vị hội tụ tại giao điểm chạy lệch. Dấu cố định phát sáng khi hiện hai nét cùng điểm giao; chỉ là hình minh hoạ.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 10200 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s4b-fix-by-crossing";
function init() { setup(cv.w, cv.h, 10200); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s4b-fix-by-crossing.dom`. Không cần mạng hay tài nguyên ngoài gói.
