# lumix/stagger 0.1.0

Lệch thời gian theo chỉ số kiểu GSAP `stagger`: phần tử i trong n bắt đầu lúc nào. Hàm thuần, không giữ gì giữa các lần gọi.
Dùng với `lumix/tween` (`tw_delay(tw_new(…), stg_delay(i, n, 60ms, From.center, 0))`) hoặc `lumix/timeline` (`tl_at`).
Chạy được trên card: cảnh thử dịch ra `.dpv` bằng `lumix.compiler-runtime/v2/tools/dpvm.py compile` (17/12/2026). Không dùng `el`, chuỗi qua hàm, `sys/`, native.

## API

| Hàm | Ý nghĩa |
|---|---|
| `enum From { start, end, center, edges, random }` | gốc của sóng; center: giữa trước (một cặp chung bậc); random: xáo trộn cố định theo seed, mỗi bậc dùng đúng một lần |
| `stg_rank(i, n, f, sd): int` | bậc của i (0 đi trước); `sd` chỉ dùng cho random; n ≤ 7900 |
| `stg_delay(i, n, each: time, f, sd): time` | `each × bậc` |
| `stg_grid(col, row, cols, rows, each, f, sd): time` | lưới, khoảng cách kiểu ô phố: start = góc trên trái, end = góc dưới phải, center = giữa, edges = góc, random = xáo cả lưới |
| `stg_ease(i, n, total: time, k: Ease): time` | trải n mốc trên `total` theo đường ease (0 tới total) |

## Ví dụ

```
for (i in 0..8) { sl[i] = tw_delay(tw_new(-12, 40, 600ms, Ease.out_bounce), stg_delay(i, 8, 80ms, From.center, 0)); }
```

## Chi phí (192x64)

Một lần gọi `stg_rank`/`stg_delay`: start/end/center/edges 44 bước, random 242 (hai lần băm): tính random một lần trong `init`
rồi lưu vào mảng. Cảnh thử `stagger-row.dom` (cùng 8 khe `lumix/tween`): 943 tb, 2410 tối đa (khung đổi đích 8 khe).
Thêm vào `.pdom`: ~3,3 KB. Bước đo bằng `packages/TESTS/run.py` trên runtime host (`rt_script`, mỗi nút cây một bước, trần 3000/khung). Card (`.dpv`) đếm theo bước nhảy lùi, lời gọi, syscall nên rẻ hơn nhiều.
