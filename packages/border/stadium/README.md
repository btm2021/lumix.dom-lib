# border/stadium 0.1.0

Bốn dàn đèn sân vận động, mỗi dàn có ba hàng đèn. Độ sáng tăng theo từng hàng; thước tín hiệu ở giữa mở ra hai phía theo nhịp khán đài.

Đặt tỉ số và tên đội cách mép dọc 20 px và mép ngang 8 px. Thước sáng là hiệu ứng trang trí, không đọc dữ liệu trận đấu.

## API

- `setup(w: int, h: int, theme: int, period: int)` khởi tạo theo kích thước thật của canvas.
- `step(dt: time)` cập nhật thời gian, giới hạn 0–100 ms mỗi khung.
- `paint()` vẽ viền trong `draw()`.

`theme` chọn màu chính và màu nhấn (0–7): 0 gold-orange, 1 jade-gold, 2 cyan-blue, 3 pink-cyan, 4 red-gold, 5 silver-blue, 6 pink-gold, 7 green-cyan. Mặc định 7 (green-cyan).
`period` là chu kỳ trọn vòng tính bằng mili giây, từ 2800 đến 12000, mặc định 5800.

## Ví dụ

Đặt khối này trong `<scene>`, trước các phần tử chữ hoặc ảnh. Canvas đục, khoảng giữa màu đen; nếu đặt sau chữ, canvas sẽ che chữ.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/stadium";
function init() { setup(cv.w, cv.h, 7, 5800); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Từ 64×32 px; nếu thiếu chiều ngang hoặc dọc, gói không vẽ. Dùng bảng màu `border/ring@2.0.0` và 48 pha mỗi chu kỳ, không cần ảnh ngoài.
Cảnh đo ở cấu hình mặc định: `packages/TESTS/scenes/border-stadium.dom`.

### Phép đo trên devkit

Với cảnh 192×64 ở trên, compiler tạo tệp `.pdp` 1936 B và `.dpv` 3492 B. `node devkit/lumix.mjs check border/stadium` chạy hai lượt, mỗi lượt 1.000 khung × 16 ms: không cắt ngân sách, kết quả hai lượt khớp nhau. Đây là kiểm thử `dp.wasm`, không phải phép đo tốc độ trên bo mạch.
