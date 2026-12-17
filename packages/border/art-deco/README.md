# border/art-deco 0.1.0

Ba bậc thang ở mỗi góc dẫn vào viên đá giữa hai thanh ngang. Khi viên đá nở, các gân ở góc lần lượt bắt sáng rồi dịu xuống.

Dùng cho tên nhà hàng hoặc sảnh đón khách. Chừa 10 px trên, dưới và 10 px mỗi bên để các nét bậc thang không cắt dấu tiếng Việt.

## API

- `setup(w: int, h: int, theme: int, period: int)` khởi tạo theo kích thước thật của canvas.
- `step(dt: time)` cập nhật thời gian, giới hạn 0–100 ms mỗi khung.
- `paint()` vẽ viền trong `draw()`.

`theme` chọn màu chính và màu nhấn (0–7): 0 gold-orange, 1 jade-gold, 2 cyan-blue, 3 pink-cyan, 4 red-gold, 5 silver-blue, 6 pink-gold, 7 green-cyan. Mặc định 0 (gold-orange).
`period` là chu kỳ trọn vòng tính bằng mili giây, từ 2800 đến 12000, mặc định 5200.

## Ví dụ

Đặt khối này trong `<scene>`, trước các phần tử chữ hoặc ảnh. Canvas đục, khoảng giữa màu đen; nếu đặt sau chữ, canvas sẽ che chữ.

```html
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "border/art-deco";
function init() { setup(cv.w, cv.h, 0, 5200); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Từ 64×32 px; nếu thiếu chiều ngang hoặc dọc, gói không vẽ. Dùng bảng màu `border/ring@2.0.0` và 48 pha mỗi chu kỳ, không cần ảnh ngoài.
Cảnh đo ở cấu hình mặc định: `packages/TESTS/scenes/border-art-deco.dom`.

### Phép đo trên devkit

Với cảnh 192×64 ở trên, compiler tạo tệp `.pdp` 1936 B và `.dpv` 3252 B. `node devkit/lumix.mjs check border/art-deco` chạy hai lượt, mỗi lượt 1.000 khung × 16 ms: không cắt ngân sách, kết quả hai lượt khớp nhau. Đây là kiểm thử `dp.wasm`, không phải phép đo tốc độ trên bo mạch.
