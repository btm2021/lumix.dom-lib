# lumix/shape 0.1.0

Hình vẽ trên canvas: thanh tiến độ, vòng tròn, đĩa, vòng tiến độ, mũi tên chỉ, nhãn MỚI/NEW/SALE/HOT và nhãn giảm giá; kèm bảng màu `Ink` mà các gói nội dung khác (icon, chart) dùng chung.

API (mọi hàm vẽ gọi trong `draw()`):
- `enum Ink { black, white, red, green, blue, yellow, amber, orange, gold, lime, cyan, magenta, pink, gray, dim, navy }`, `ink(k): color`
- `frame(x, y, w, h, k)` viền 1 px; `bar(x, y, w, h, pct, fg, bg)`, `vbar(...)` thanh ngang/dọc, pct 0..100
- `disc(cx, cy, r, k)`, `ring(cx, cy, r, k)` (r 0..64); `ring_pct(cx, cy, r, pct, fg, bg)` vòng tiến độ từ 12 giờ theo chiều kim đồng hồ
- `enum Dir { up, down, left, right }`, `arrow(x, y, s, d, k)`: tam giác đặc, đỉnh ở (x, y), dài s (1..32)
- `enum Badge { moi, neww, sale, hot, pct }`, `badge(x, y, b, n, bg, fg)` (n: phần trăm của `Badge.pct`), `badge_w(b, n)`; nhiều nhãn trong một `draw()`: gọi mọi `badge_box(x, y, b, n, bg, fg)` trước, rồi mọi `badge_text(x, y, b, n, fg)`

Ví dụ:
```
import { Ink, Badge, bar, badge } from "lumix/shape";
function draw() { clear(#000000); bar(4, 4, 80, 6, pct, Ink.green, Ink.dim); badge(4, 50, Badge.sale, 0, Ink.red, Ink.white); }
```

Luật card: màu của `fill()`/`pixel()` phải biết lúc dịch, nên màu là tên `Ink` (hàm `ink()` trả hằng; compiler card đổi thành chỉ số bảng màu), không nhận `color` tính lúc chạy. Card xếp lớp: fill/pixel trước, chữ sau: hàm có chữ (`badge`, `badge_text`) gọi sau mọi fill. Font canvas chưa có chữ Việt: nhãn MỚI là "MOI" + dấu vẽ bằng pixel.

Chi phí đo (host `rt_script`, 192x64, bước/lần vẽ, ngoài `clear` 789): `frame` ~110, `bar` ~75, `arrow` s=6 ~215, `badge` ~100–135, `disc` r=10 ~720, `ring` r=10 ~1250, `ring_pct` r=8 ~1450, r=12 ~2150. Mỗi lời gọi `ink()` ~10–15 bước trên host (trên card là hằng). Cảnh thử `TESTS/scenes/shape-basic.dom`: tb 820, tối đa 6051 (vẽ lại tất cả mỗi 100 ms, `budget="8000"`). Trên card (`.dpv`): 2612 B, dịch được.
