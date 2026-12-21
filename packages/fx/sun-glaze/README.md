# fx/sun-glaze 0.1.0

Một dải sáng nửa trong suốt lướt qua thứ đã vẽ sẵn (ảnh, khối màu, chữ) mà không dùng canvas: dải là một `<div>` có nền màu, gói chỉ đổi vị trí
và độ mờ của nó, nên hình bên dưới vẫn thấy. Khác `fx/sweep`, `bg/sweep` (vẽ lên canvas đục, thay mặt hình).

Dùng: mỗi dải là một `<div>` có `background`, đặt SAU nội dung cần quét. `sunglaze_add(e)` (tối đa 4), `sunglaze_setup(from, to, ms, pause, opacity, axis, stagger, linear)`
một lần ở `init()`, `sunglaze_step(dt)` ở `update()`.

- `from`, `to`: vị trí cạnh trái (axis 0) hoặc cạnh trên (axis 1) lúc bắt đầu và kết thúc, px; đặt `from` và `to` ngoài tấm để dải vào và ra.
- `ms`: thời gian lướt; `pause`: nghỉ giữa hai lần; `opacity` 0..255 (gợi ý 60..120); `stagger`: lệch giữa các dải; `linear` 1 = tốc độ đều (ngoài ra ease-out).

## Ví dụ

```
<div id="b0" rect="-40,0,22,64" style="background: #ffe08a"></div>
...
<script>
import { sunglaze_add, sunglaze_setup, sunglaze_step } from "fx/sun-glaze";
function init() { sunglaze_add(#b0); sunglaze_setup(-40, 200, 2400, 600, 90, 0, 0, 0); }
function update(dt: time) { sunglaze_step(dt); }
</script>
```
