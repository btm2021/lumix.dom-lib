# bg/double-helix 0.1.0

Hai chuỗi xoắn kép quấn quanh một trục ngang. Các cầu nối đổi chiều cao, còn sợi gần luân phiên che sợi xa ở mỗi giao điểm.

Dùng cho phòng thí nghiệm; chữ nên đặt sát mép trên để không trùng các giao điểm. Canvas đục: đặt trước chữ hoặc ảnh trong `<scene>`.

## API

- `setup(w: int, h: int, tone: int, period: int)` gọi một lần trong `init()`.
- `step(dt: time)` cập nhật thời gian; mỗi lần nhận tối đa 100 ms.
- `paint()` chỉ gọi từ `draw()` của canvas.

- `tone`: 0 = lagoon, 1 = orchid, 2 = jade (mặc định 0).
- `period`: 3.600–24.000 ms cho một vòng, mặc định 8.500 ms.

## Ví dụ

Đặt khối này trong `<scene size="192x64">`:

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "bg/double-helix";
function init() { setup(cv.w, cv.h, 0, 8500); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Mốc vẽ cách nhau 40 ms. Cảnh thử dùng ngân sách mặc định 3.000 bước VM/khung trên K3; với tấm lớn hơn, kiểm lại ngân sách theo diện tích vẽ.

Cảnh mặc định 192×64: `.pdp` 1936 B và `.dpv` 748 B. Devkit `92cced0`, 17/12/2026: hai lượt × 1.000 khung ở 16 ms/khung trên `dp.wasm` cho cùng kết quả, không có lần cắt do vượt ngân sách. Đó là phép thử trên máy, không phải số đo trên bo.

Cảnh thử: [bg-double-helix.dom](../../TESTS/scenes/bg-double-helix.dom).
