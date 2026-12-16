# lumix/tween 0.1.0

Giá trị chạy từ a tới b theo thời gian: ease (`lumix/ease`), delay, lặp n lần hoặc mãi, qua lại (yoyo), dừng, tua, đổi đích.
16 khe. Kiểu "kéo": scene gọi `tw_step(dt)` mỗi khung rồi đọc `tw_val(s)` gán vào thuộc tính (`#hop.x = tw_val(s);`),
vì gói không giữ được tay nắm phần tử trên card.
Một thuộc tính chạy thẳng hoặc lặp đơn giản thì dùng `tween(e.prop, …)` của lõi (0 bước script); gói này cho khi cần ease,
delay, số lần lặp, hay giá trị không phải thuộc tính (màu, số trong chữ). `lumix/motion` (rung, pop trên `el`) giữ nguyên,
không trùng việc.
Chạy được trên card: cảnh thử dịch ra `.dpv` bằng `lumix.compiler-runtime/v2/tools/dpvm.py compile` (17/12/2026). Không dùng `el`, chuỗi qua hàm, `sys/`, native.

## API

| Hàm | Ý nghĩa |
|---|---|
| `tw_new(a, b, ms: time, k: Ease): int` | khe mới đang chạy; -1 khi hết 16 khe |
| `tw_delay(s, ms: time): int`, `tw_repeat(s, n): int`, `tw_yoyo(s, on): int` | chờ trước lượt đầu; thêm n lượt (-1 mãi); lượt chẵn chạy ngược. Trả lại `s` để lồng: `tw_yoyo(tw_repeat(tw_new(…), -1), true)`. Có hiệu lực ở `tw_step` kế |
| `tw_step(dt: time)` | đẩy mọi khe; gọi một lần mỗi khung |
| `tw_val(s): int`, `tw_done(s): bool` | giá trị hiện tại; xong mọi lượt (không bao giờ với -1) |
| `tw_pause(s, on)`, `tw_seek(s, ms: time)`, `tw_restart(s)` | dừng/chạy tiếp; nhảy tới ms (tính cả delay); chạy lại |
| `tw_to(s, b, ms: time)` | đổi đích: từ giá trị đang hiện tới b (giá đổi, thanh dài ra) |
| `tw_free(s)` | trả khe |
| `tw_at(a, b, dur, delay, k, rep, yoyo, ms): int` | dạng thuần: giá trị tại ms (timeline dùng cùng luật) |
| `tw_total(dur, delay, rep): int` | tổng ms, -1 khi lặp mãi |

Đồng hồ lặp mãi được gấp theo chu kỳ, khe xong thì đồng hồ dừng: chạy hàng tháng không tràn int32.

## Ví dụ

```
import { tw_new, tw_delay, tw_repeat, tw_yoyo, tw_step, tw_val } from "lumix/tween";
import { Ease } from "lumix/ease";
let s = 0;
function init() { s = tw_yoyo(tw_repeat(tw_delay(tw_new(0, 120, 900ms, Ease.inout_sine), 300ms), -1), true); }
function update(dt: time) { tw_step(dt); #mui_ten.x = tw_val(s); }
```

## Chi phí (192x64)

`tw_step`: ~250 bước mỗi khe đang chạy, ~40 mỗi khe đã xong. 8 khe chạy cùng lúc ~1900 bước/khung (gần trần 3000: giữ ≤ 8).
Cảnh thử `tween-basic.dom` (4 khe): 771 tb, 1190 tối đa. Thêm vào `.pdom`: ~6,7 KB (gồm `lumix/ease`).
Bước đo bằng `packages/TESTS/run.py` trên runtime host (`rt_script`, mỗi nút cây một bước, trần 3000/khung). Card (`.dpv`) đếm theo bước nhảy lùi, lời gọi, syscall nên rẻ hơn nhiều.
