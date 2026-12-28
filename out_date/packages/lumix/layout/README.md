# lumix/layout 0.1.0

Hộp theo khung cho mọi cỡ tấm: khung K1..K7 của tấm (cùng luật `css.py` và `scene.frame`), chia theo tỷ lệ vàng (phi), các ô chuẩn của biển (main, side, head, body), cột đều có khe. Hàm số nguyên thuần: gọi với hằng (cỡ tấm, số) thì compiler card tính luôn lúc dịch (0 bước trên card).

API:
- `frame_of(w, h)` 1..7; `phi(n)` = n·0,618; `phi_minor(n)` = n − phi(n)
- `enum Slot { full, main, side, head, body }`; `slot_x/slot_y/slot_w/slot_h(s, w, h, g)` (g: khe giữa các phần)
  - K1..K4 (rộng): main = trái, rộng phi(w − g); side = phần phải. K5..K7 (vuông, đứng): main = trên, cao phi(h − g); side = dưới
  - head = dải trên của main (phần nhỏ của phi), body = phần còn lại; K1 (≥ 6:1) không đủ cao: head = body = main
- `col_w(n, w, g)`, `col_x(i, n, w, g)`, `col_last_w(n, w, g)` (cột cuối nhận phần dư)

Ví dụ (tính một lần trong `init()`):
```
import { Slot, slot_x, slot_w } from "lumix/layout";
const W = 192; const H = 64;
let sx = 0; let sw = 0;
function init() { sx = slot_x(Slot.side, W, H, 2); sw = slot_w(Slot.side, W, H, 2); }
```

Module không đọc được `scene.w`/`scene.h` (luật của trình dịch): truyền vào. `scene.w`/`scene.h` hiện đọc ra 0 khi nướng `--pdom 3` (báo cáo l174), nên cảnh thử ghi cỡ bằng hằng.
Chi phí: host ~85 bước mỗi lời gọi `slot_*`; card 0 khi đối số là hằng. Cảnh thử `layout-k3.dom` (192x64): tb 30, tối đa 1661; `layout-k6.dom` (64x128): tb 24, tối đa 1219. Trên card (`.dpv`): `layout-k3` 2028 B; `layout-k6` không dịch (`dpvm`: "the compiler targets 192x64").
Chưa làm: dạng component CSS (`.dcss` với biến thể `k1:`..`k7:`): biến thể đã có trong `css.py`, chờ cú pháp component.
