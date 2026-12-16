# lumix/ease 0.1.0

Đường cong ease trên số nguyên Q16: `t` và kết quả đi từ 0 tới 65536 (= 0..1); back và elastic cố ý vượt ra ngoài một chút.
28 đường: `linear` và 9 họ × (in, out, inout): quad, cubic, quart, quint, sine, expo, back, elastic, bounce. Mọi họ viết dạng "in";
out(t) = 1 − in(1 − t), inout ghép hai nửa. 2^-x tính bằng dịch bit + đa thức bậc ba (sai số < 1e-4), không bảng, không mảng.
Chạy được trên card: cảnh thử dịch ra `.dpv` bằng `lumix.compiler-runtime/v2/tools/dpvm.py compile` (17/12/2026). Không dùng `el`, chuỗi qua hàm, `sys/`, native.

## API

| Hàm | Ý nghĩa |
|---|---|
| `EQ` | 65536 (1.0 trong Q16) |
| `enum Ease { linear, in_quad, out_quad, inout_quad, … in_bounce, out_bounce, inout_bounce }` | đường cong |
| `ease(k: Ease, t): int` | tiến độ đã ease, Q16; `t` bị kẹp 0..65536 |
| `ease_code(k: int, t): int` | như trên với `int(k)` (dạng mà tween/timeline lưu trong mảng) |
| `ease_lerp(a, b, k: Ease, t): int` | a → b theo đường k ở tiến độ t |
| `ease_t(ms, dur): int` | tiến độ Q16 của ms trong khoảng dur (kẹp) |
| `ease_steps(n, t): int` | n bậc nhảy (như CSS `steps(n, end)`) |

## Ví dụ

```
import { ease_lerp, ease_t, Ease } from "lumix/ease";
let clk = 0;
function update(dt: time) {
  clk = min(clk + int(dt), 800);
  #logo.y = ease_lerp(-16, 4, Ease.out_back, ease_t(clk, 800));
}
```

## Chi phí (192x64)

Một lần gọi: linear 28 bước, quad 96, cubic 114, quint 123, sine 103, back 109, bounce 134–145, expo 148, elastic 168.
Cảnh thử `ease-curves.dom` (5 lần mỗi khung): 618 bước/khung tb, 635 tối đa. Thêm vào `.pdom`: ~6,1 KB (cả `ease_code`, mọi họ).
Bước đo bằng `packages/TESTS/run.py` trên runtime host (`rt_script`, mỗi nút cây một bước, trần 3000/khung). Card (`.dpv`) đếm theo bước nhảy lùi, lời gọi, syscall nên rẻ hơn nhiều.

Hàm viết phẳng (không gọi lồng) vì board đếm độ lồng qua lời gọi, trần 32 mức; `ease_code` sâu 13 mức.
Thử: `packages/TESTS/scenes/ease-curves.dom` so 112 điểm với công thức chuẩn (sai lệch ≤ 400/65536).
