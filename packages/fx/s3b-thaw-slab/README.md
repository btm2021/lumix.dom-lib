# fx/s3b-thaw-slab 0.1.0

Tảng băng tách thành bốn khối theo đường nứt. Vết nêm sáng hiện trong khe lúc tách, các khối nhập lại từ từ.

## API

`setup(w, h, period)` nhận kích thước và chu kỳ 10400 ms (3.600–24.000 ms), `step(dt)` lấy thời gian khung, `paint()` vẽ. Canvas đen đục: đặt trước nội dung. 

## Ví dụ

```html
<scene size="192x64">
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { setup, step, paint } from "fx/s3b-thaw-slab";
function init() { setup(cv.w, cv.h, 10400); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/fx-s3b-thaw-slab.dom`. Không cần mạng hay tài nguyên ngoài gói.
