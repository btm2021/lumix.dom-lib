# lumix/color 0.1.0

Màu trên kiểu `color` của lõi (`int(c)` là `0xRRGGBB`): kênh, trộn Q16, dải nhiều điểm (cả dạng vòng), HSV hai chiều,
8 bảng màu chủ đề, độ sáng, cộng sáng, và hạ về số bit tấm hiện được (card 4..6 bit mỗi kênh). Lõi đã có `mix(c1, c2, fix)`, `rgb(r, g, b)`.
Chạy được trên card: cảnh thử dịch ra `.dpv` bằng `lumix.compiler-runtime/v2/tools/dpvm.py compile` (17/12/2026). Không dùng `el`, chuỗi qua hàm, `sys/`, native.

## API

| Hàm | Ý nghĩa |
|---|---|
| `col_r(c)`, `col_g(c)`, `col_b(c)`, `col_hex(0xRRGGBB)` | kênh 0..255; màu từ số |
| `col_lerp(a, b, t)` | a → b, t Q16 (kẹp) |
| `col_grad_new()`, `col_grad_add(g, c)`, `col_grad(g, t)`, `col_grad_loop(g, t)` | dải 2..8 điểm chia đều (tối đa 4 dải); `loop`: điểm cuối nối về đầu, t quay vòng mỗi 65536 (cầu vồng chạy) |
| `col_hsv(h, s, v)`, `col_hue(c)`, `col_sat(c)`, `col_val(c)` | h theo độ (quay vòng), s, v 0..255 |
| `enum Pal { tet, noel, ocean, sunset, neon, gold, forest, mono }`, `col_pal(p, i)` | 5 màu mỗi bảng: nền, tối, chính, nhấn, sáng (i quay vòng) |
| `col_scale(c, k)`, `col_add(a, b)` | độ sáng (256 giữ nguyên); cộng sáng, dừng ở 255 |
| `col_bits(c, n)`, `col_6bit(c)` | giữ n bit cao mỗi kênh; như tấm 6 bit hiện |

## Ví dụ

```
import { col_grad_new, col_grad_add, col_grad_loop, col_6bit } from "lumix/color";
let g = 0;
let tt = 0;
function init() { g = col_grad_new(); col_grad_add(g, #ff0000); col_grad_add(g, #ffcc00); col_grad_add(g, #00ccff); }
function update(dt: time) { tt = tt + int(dt) * 16; #vien.color = col_6bit(col_grad_loop(g, tt)); }
```

## Chi phí (192x64)

Một lần gọi: `col_pal` 38 bước, `col_6bit` 44, `col_hsv` 86, `col_lerp` 102, `col_grad` 151. Cảnh thử `color-grad.dom`
(10 lần ghi màu mỗi khung): 1438 tb, 1447 tối đa. Thêm vào `.pdom`: 1–3 KB tuỳ hàm dùng. Bước đo bằng `packages/TESTS/run.py` trên runtime host (`rt_script`, mỗi nút cây một bước, trần 3000/khung). Card (`.dpv`) đếm theo bước nhảy lùi, lời gọi, syscall nên rẻ hơn nhiều.
Bảng màu nạp vào mảng ở lần gọi đầu (không dùng mảng có khởi tạo: lỗi `dpvm.py`, xem báo cáo l174).
