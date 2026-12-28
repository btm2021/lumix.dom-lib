# border/basket-weave 0.1.0

Các dải đan bắt chéo trên dưới, có bóng tối ở mép nối để giữ cảm giác nổi. Hai nhóm nan lần lượt nhận ánh sáng.

Dùng với tiêu đề thủ công hoặc đặc sản. Chừa 7 px trên dưới, 5 px hai bên; các ô lẻ được căn giữa thay vì cắt nửa nan.

## API

- `setup(w: int, h: int, theme: int, period: int)` khởi tạo theo kích thước thật của canvas.
- `step(dt: time)` cập nhật thời gian, giới hạn 0–100 ms mỗi khung.
- `paint()` vẽ viền trong `draw()`.

`theme` chọn màu chính và màu nhấn (0–7): 0 gold-orange, 1 jade-gold, 2 cyan-blue, 3 pink-cyan, 4 red-gold, 5 silver-blue, 6 pink-gold, 7 green-cyan. Mặc định 0 (gold-orange).
`period` là chu kỳ trọn vòng tính bằng mili giây, từ 2800 đến 12000, mặc định 4900.

## Ví dụ

Đặt khối này trong `<scene>`, trước các phần tử chữ hoặc ảnh. Canvas đục, khoảng giữa màu đen; nếu đặt sau chữ, canvas sẽ che chữ.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/basket-weave";
function init() { setup(cv.w, cv.h, 0, 4900); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Từ 64×32 px; nếu thiếu chiều ngang hoặc dọc, gói không vẽ. Dùng bảng màu `border/ring@2.0.0` và 48 pha mỗi chu kỳ, không cần ảnh ngoài.
Cảnh đo ở cấu hình mặc định: `packages/TESTS/scenes/border-basket-weave.dom`.

### Phép đo trên devkit

Với cảnh 192×64 ở trên, compiler tạo tệp `.pdp` 1936 B và `.dpv` 4508 B. `node devkit/lumix.mjs check border/basket-weave` chạy hai lượt, mỗi lượt 1.000 khung × 16 ms: không cắt ngân sách, kết quả hai lượt khớp nhau. Đây là kiểm thử `dp.wasm`, không phải phép đo tốc độ trên bo mạch.
