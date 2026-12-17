# bg/rice-terraces 0.1.0

Ruộng bậc thang ôm sườn đồi. Vệt sáng trên bờ thửa trượt dọc theo từng kênh dẫn nước, trong khi đường đồng mức đứng yên.

Chọn màu jade cho biển nông sản và tea cho mùa lúa chín. Chừa phía trên cho tên vùng trồng. Canvas đục: đặt trước chữ hoặc ảnh trong `<scene>`.

## API

- `setup(w: int, h: int, tone: int, period: int)` gọi một lần trong `init()`.
- `step(dt: time)` cập nhật thời gian; mỗi lần nhận tối đa 100 ms.
- `paint()` chỉ gọi từ `draw()` của canvas.

- `tone`: 0 = jade, 1 = tea, 2 = lagoon (mặc định 0).
- `period`: 3.600–24.000 ms cho một vòng, mặc định 14.400 ms.

## Ví dụ

Đặt khối này trong `<scene size="192x64">`:

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/rice-terraces";
function init() { setup(cv.w, cv.h, 0, 14400); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Mốc vẽ cách nhau 40 ms. Cảnh thử dùng ngân sách mặc định 3.000 bước VM/khung trên K3; với tấm lớn hơn, kiểm lại ngân sách theo diện tích vẽ.

Cảnh mặc định 192×64: `.pdp` 1936 B và `.dpv` 1096 B. Devkit `92cced0`, 17/12/2026: hai lượt × 1.000 khung ở 16 ms/khung trên `dp.wasm` cho cùng kết quả, không có lần cắt do vượt ngân sách. Đó là phép thử trên máy, không phải số đo trên bo.

Cảnh thử: [bg-rice-terraces.dom](../../TESTS/scenes/bg-rice-terraces.dom).
