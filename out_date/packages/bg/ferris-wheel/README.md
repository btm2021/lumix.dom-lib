# bg/ferris-wheel 0.1.0

Tám cabin luôn giữ phương thẳng đứng dù vành đu quay đang chuyển động. Hai chân đế, trục và nan hoa giúp nhận ra hình vòng quay cả trên tấm tối.

Chừa khoảng bên phải cho lịch hoạt động hoặc tên khu vui chơi. Canvas đục: đặt trước chữ hoặc ảnh trong `<scene>`.

## API

- `setup(w: int, h: int, tone: int, period: int)` gọi một lần trong `init()`.
- `step(dt: time)` cập nhật thời gian; mỗi lần nhận tối đa 100 ms.
- `paint()` chỉ gọi từ `draw()` của canvas.

- `tone`: 0 = orchid, 1 = lagoon, 2 = citrine (mặc định 0).
- `period`: 3.600–24.000 ms cho một vòng, mặc định 19.700 ms.

## Ví dụ

Đặt khối này trong `<scene size="192x64">`:

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/ferris-wheel";
function init() { setup(cv.w, cv.h, 0, 19700); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Mốc vẽ cách nhau 40 ms. Cảnh thử dùng ngân sách mặc định 3.000 bước VM/khung trên K3; với tấm lớn hơn, kiểm lại ngân sách theo diện tích vẽ.

Cảnh mặc định 192×64: `.pdp` 1936 B và `.dpv` 1660 B. Devkit `92cced0`, 17/12/2026: hai lượt × 1.000 khung ở 16 ms/khung trên `dp.wasm` cho cùng kết quả, không có lần cắt do vượt ngân sách. Đó là phép thử trên máy, không phải số đo trên bo.

Cảnh thử: [bg-ferris-wheel.dom](../../TESTS/scenes/bg-ferris-wheel.dom).
