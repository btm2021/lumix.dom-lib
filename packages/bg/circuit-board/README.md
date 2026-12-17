# bg/circuit-board 0.1.0

Những đường mạch in chuyển hướng 45° trước khi chạm chân IC. Điểm sáng chạy từ hai mép vào tâm theo lượt, dừng đúng chân nối.

Dùng làm nền sản phẩm điện tử. Đặt nhãn ngắn lên mặt IC hoặc thêm tiêu đề dọc mép trên. Canvas đục: đặt trước chữ hoặc ảnh trong `<scene>`.

## API

- `setup(w: int, h: int, tone: int, period: int)` gọi một lần trong `init()`.
- `step(dt: time)` cập nhật thời gian; mỗi lần nhận tối đa 100 ms.
- `paint()` chỉ gọi từ `draw()` của canvas.

- `tone`: 0 = jade, 1 = lagoon, 2 = indigo (mặc định 0).
- `period`: 3.600–24.000 ms cho một vòng, mặc định 5.600 ms.

## Ví dụ

Đặt khối này trong `<scene size="192x64">`:

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/circuit-board";
function init() { setup(cv.w, cv.h, 0, 5600); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Mốc vẽ cách nhau 40 ms. Cảnh thử dùng ngân sách mặc định 3.000 bước VM/khung trên K3; với tấm lớn hơn, kiểm lại ngân sách theo diện tích vẽ.

Cảnh mặc định 192×64: `.pdp` 1936 B và `.dpv` 1444 B. Devkit `92cced0`, 17/12/2026: hai lượt × 1.000 khung ở 16 ms/khung trên `dp.wasm` cho cùng kết quả, không có lần cắt do vượt ngân sách. Đó là phép thử trên máy, không phải số đo trên bo.

Cảnh thử: [bg-circuit-board.dom](../../TESTS/scenes/bg-circuit-board.dom).
