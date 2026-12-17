# bg/zigzag 0.1.0

Ba dải gấp khúc móc vào nhau như vải xương cá. Các đỉnh nhọn chạy ngang nhưng khoảng cách giữa các lớp không đổi.

Dùng làm nền biển thể thao; có thể cắt thành dải thấp phía dưới bảng điểm. Canvas đục: đặt trước chữ hoặc ảnh trong `<scene>`.

## API

- `setup(w: int, h: int, tone: int, period: int)` gọi một lần trong `init()`.
- `step(dt: time)` cập nhật thời gian; mỗi lần nhận tối đa 100 ms.
- `paint()` chỉ gọi từ `draw()` của canvas.

- `tone`: 0 = jade, 1 = tea, 2 = orchid (mặc định 0).
- `period`: 3.600–24.000 ms cho một vòng, mặc định 5.600 ms.

## Ví dụ

Đặt khối này trong `<scene size="192x64">`:

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/zigzag";
function init() { setup(cv.w, cv.h, 0, 5600); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Mốc vẽ cách nhau 40 ms. Cảnh thử dùng ngân sách mặc định 3.000 bước VM/khung trên K3; với tấm lớn hơn, kiểm lại ngân sách theo diện tích vẽ.

Cảnh mặc định 192×64: `.pdp` 1936 B và `.dpv` 648 B. Devkit `92cced0`, 17/12/2026: hai lượt × 1.000 khung ở 16 ms/khung trên `dp.wasm` cho cùng kết quả, không có lần cắt do vượt ngân sách. Đó là phép thử trên máy, không phải số đo trên bo.

Cảnh thử: [bg-zigzag.dom](../../TESTS/scenes/bg-zigzag.dom).
