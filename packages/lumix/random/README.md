# lumix/random 0.1.0

Ngẫu nhiên tất định trên int32 (nhân tràn quay vòng, dịch có mặt nạ): cùng seed ra cùng số trên máy tính và card.
Ba thứ: `rnd_hash` (không trạng thái: cùng (x, seed) cùng số, để chọn theo chỉ số), 8 dòng xorshift32 độc lập, value noise
1D/2D mượt. Không đụng `rand()`/`seed()` của lõi nên dùng gói này không làm lệch dãy ngẫu nhiên của ai khác.
Chạy được trên card: cảnh thử dịch ra `.dpv` bằng `lumix.compiler-runtime/v2/tools/dpvm.py compile` (17/12/2026). Không dùng `el`, chuỗi qua hàm, `sys/`, native.

## API

| Hàm | Ý nghĩa |
|---|---|
| `rnd_hash(x, sd): int` | 0..2^31-1 |
| `rnd_seed(st, sd)`, `rnd_next(st): int` | dòng st (0..7); số kế 0..2^31-1 |
| `rnd_int(st, n)`, `rnd_range(st, a, b)`, `rnd_chance(st, pct): bool` | 0..n-1; a..b; đúng pct lần trong 100 |
| `rnd_noise1(x, sd)`, `rnd_noise2(x, y, sd)` | 0..65535 mượt; toạ độ Q8 (256 = một ô) |

## Ví dụ

```
import { rnd_noise1 } from "lumix/random";
let x = 0;
function update(dt: time) { x = x + int(dt) / 4; #la.y = 8 + rnd_noise1(x, 11) / 2048; }
```

## Chi phí (192x64)

Một lần gọi: `rnd_int` 49 bước, `rnd_hash` 83, `rnd_noise1` 233, `rnd_noise2` ~293. Cảnh thử `random-noise.dom`
(6 giá trị noise mỗi khung): 1922 bước/khung. Noise đắt: ≤ 10 lần mỗi khung. Thêm vào `.pdom`: 0,7–2,7 KB. Bước đo bằng `packages/TESTS/run.py` trên runtime host (`rt_script`, mỗi nút cây một bước, trần 3000/khung). Card (`.dpv`) đếm theo bước nhảy lùi, lời gọi, syscall nên rẻ hơn nhiều.
Thử: cảnh so giá trị băm, dòng và noise với mô hình JavaScript cùng phép int32 (nhân tràn).
