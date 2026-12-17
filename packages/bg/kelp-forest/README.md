# bg/kelp-forest 0.1.0

Các dải rong chuyển động chậm theo dòng nước. Tia sáng đi từ mặt nước xuống từng lớp rong; phần ngọn uốn nhiều hơn gốc.

Đặt tên cửa hàng hoặc tên món ở nửa trên. Màu marine cho nước sâu, jade cho vùng nước nông. Canvas đục: đặt trước chữ hoặc ảnh trong `<scene>`.

## API

- `setup(w: int, h: int, tone: int, period: int)` gọi một lần trong `init()`.
- `step(dt: time)` cập nhật thời gian; mỗi lần nhận tối đa 100 ms.
- `paint()` chỉ gọi từ `draw()` của canvas.

- `tone`: 0 = lagoon, 1 = marine, 2 = jade (mặc định 0).
- `period`: 3.600–24.000 ms cho một vòng, mặc định 8.200 ms.

## Ví dụ

Đặt khối này trong `<scene size="192x64">`:

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/kelp-forest";
function init() { setup(cv.w, cv.h, 0, 8200); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Mốc vẽ cách nhau 40 ms. Cảnh thử dùng ngân sách mặc định 3.000 bước VM/khung trên K3; với tấm lớn hơn, kiểm lại ngân sách theo diện tích vẽ.

Cảnh mặc định 192×64: `.pdp` 1936 B và `.dpv` 1004 B. Devkit `92cced0`, 17/12/2026: hai lượt × 1.000 khung ở 16 ms/khung trên `dp.wasm` cho cùng kết quả, không có lần cắt do vượt ngân sách. Đó là phép thử trên máy, không phải số đo trên bo.

Cảnh thử: [bg-kelp-forest.dom](../../TESTS/scenes/bg-kelp-forest.dom).
