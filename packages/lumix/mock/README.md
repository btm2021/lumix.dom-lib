# lumix/mock 0.1.0

Dữ liệu giả cho xem trước trong Studio và cho test: giá vàng, tỷ giá USD, nhiệt độ, số khách, phần trăm; mỗi thứ là một bước ngẫu nhiên có hạt, đổi theo chu kỳ cố định. Tất định: cùng hạt cùng giá trị từng khung. Dùng bộ sinh LCG riêng, không làm lệch dãy `rand()` của cảnh.

API:
- `enum Feed { gold, usd, temp, visitors, pct }`: gold VND/chỉ (~7 700 000, bước 10 000), usd VND (~25 400, bước 5), temp °C (18..38), visitors chỉ tăng, pct 0..100
- `mock_setup(sd, periodms)` (gọi trước, trong `init()`), `mock_step(dt)` (trong `update()`), `mock_tick()` (một bước ngay)
- `mock_val(f)`, `mock_prev(f)` (giá trị trước bước cuối), `mock_ticks()`, `mock_rand(n)` (0..n-1)

Ví dụ: `text(2, 2, "SJC " + vnd(mock_val(Feed.gold)), #ffcc00);`

Tham số (`lumix.json`): `seed`, `period`. Chi phí: cảnh thử `mock-feed.dom`: tb 51, tối đa 1184 (5 dòng chữ vẽ lại). Trên card (`.dpv`): 1200 B, dịch được.
Ghi chú: mảng giá trị không có giá trị khởi tạo (gán trong `mock_setup`) vì `.dpv` đang lỗi với mảng khởi tạo.
