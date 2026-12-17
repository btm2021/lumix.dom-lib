# border/cloud-scroll 0.1.0

Hai tầng mây cuộn ở mỗi góc như họa tiết trên tranh lụa. Các dải nâng lên chậm, đổi độ sáng ngược pha với vầng trăng mảnh ở giữa.

Dành cho bảng trà hoặc nội dung Trung thu. Chừa 12 px ở mép trên và dưới, 4 px cạnh trái và phải.

## API

- `setup(w: int, h: int, theme: int, period: int)` khởi tạo theo kích thước thật của canvas.
- `step(dt: time)` cập nhật thời gian, giới hạn 0–100 ms mỗi khung.
- `paint()` vẽ viền trong `draw()`.

`theme` chọn màu chính và màu nhấn (0–7): 0 gold-orange, 1 jade-gold, 2 cyan-blue, 3 pink-cyan, 4 red-gold, 5 silver-blue, 6 pink-gold, 7 green-cyan. Mặc định 5 (silver-blue).
`period` là chu kỳ trọn vòng tính bằng mili giây, từ 2800 đến 12000, mặc định 7800.

## Ví dụ

Đặt khối này trong `<scene>`, trước các phần tử chữ hoặc ảnh. Canvas đục, khoảng giữa màu đen; nếu đặt sau chữ, canvas sẽ che chữ.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/cloud-scroll";
function init() { setup(cv.w, cv.h, 5, 7800); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Từ 64×32 px; nếu thiếu chiều ngang hoặc dọc, gói không vẽ. Dùng bảng màu `border/ring@2.0.0` và 48 pha mỗi chu kỳ, không cần ảnh ngoài.
Cảnh đo ở cấu hình mặc định: `packages/TESTS/scenes/border-cloud-scroll.dom`.

### Phép đo trên devkit

Với cảnh 192×64 ở trên, compiler tạo tệp `.pdp` 1936 B và `.dpv` 4156 B. `node devkit/lumix.mjs check border/cloud-scroll` chạy hai lượt, mỗi lượt 1.000 khung × 16 ms: không cắt ngân sách, kết quả hai lượt khớp nhau. Đây là kiểm thử `dp.wasm`, không phải phép đo tốc độ trên bo mạch.
