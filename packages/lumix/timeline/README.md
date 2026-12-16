# lumix/timeline 0.1.0

Xếp tween trên trục thời gian kiểu GSAP, ghi vào **kênh** đánh số 0..15 mà scene đọc (`#tieu_de.y = tl_val(0);`).
Trên card gói không giữ tay nắm phần tử hay hàm làm giá trị, nên: đích là số kênh, "call" là **cue** (số) scene lấy bằng
`tl_poll()`. Dựng trong `init()`, rồi `tl_play` và `tl_step(dt)` mỗi khung. Tối đa 4 timeline, 48 tween, 16 cue, 8 nhãn mỗi timeline.
Chạy được trên card: cảnh thử dịch ra `.dpv` bằng `lumix.compiler-runtime/v2/tools/dpvm.py compile` (17/12/2026). Không dùng `el`, chuỗi qua hàm, `sys/`, native.

## Vị trí của thứ thêm kế tiếp (dùng một lần; mặc định: cuối timeline)

| Viết | GSAP |
|---|---|
| `tl_offset(t, -200ms)` / `tl_offset(t, 300ms)` | `"-=200"` / `"+=300"` |
| `tl_with(t, 0ms)` | `"<"` (cùng lúc với thứ vừa thêm) |
| `tl_at(t, 1500ms)` | vị trí tuyệt đối |
| `tl_label(t, L)`, `tl_at_label(t, L, 200ms)` | nhãn (số 0..7) và `"nhãn+=200"` |

## API

| Hàm | Ý nghĩa |
|---|---|
| `tl_new(): int` | timeline rỗng |
| `tl_to(t, ch, a, b, ms: time, k: Ease): int`, `tl_set(t, ch, v)` | tween kênh ch; đặt giá trị (tween 0 ms) |
| `tl_wait(t, ms: time)`, `tl_cue(t, id)` | khoảng trống; cue (thay `.call()`) |
| `tl_nest(cha, con)` | lồng: con chạy theo đồng hồ của cha từ vị trí hiện tại (dựng xong con, cả repeat/yoyo, trước khi lồng) |
| `tl_repeat(t, n)`, `tl_yoyo(t, on)` | lặp (-1 mãi), qua lại |
| `tl_play`, `tl_pause`, `tl_seek(t, ms)`, `tl_restart` | điều khiển timeline gốc; tua không bắn cue |
| `tl_step(dt)`, `tl_val(ch)`, `tl_poll(): int` | đẩy và ghi kênh; đọc kênh; cue kế (-1 khi hết; giữ 8, tràn thì bỏ cũ nhất) |
| `tl_time`, `tl_len`, `tl_total`, `tl_done` | đồng hồ, độ dài một lượt, tổng (-1 mãi), xong chưa |

Luật kênh: kênh hiện giá trị của tween **bắt đầu muộn nhất** trong số đã bắt đầu; trước khi có tween nào bắt đầu, hiện giá trị
"from" của tween sớm nhất. Một kênh thuộc một timeline (timeline lồng tính là của cha). Không có gì chạy thì `tl_step` về ngay.

## Ví dụ (mẫu "timeline" trong thiết kế lib)

```
import { tl_new, tl_to, tl_offset, tl_cue, tl_wait, tl_play, tl_step, tl_val, tl_poll } from "lumix/timeline";
import { Ease } from "lumix/ease";
let t = 0;
function init() {
  t = tl_new();
  tl_to(t, 0, -8, 4, 500ms, Ease.out_back);      // tiêu đề rơi xuống
  tl_offset(t, -200ms);
  tl_to(t, 1, 0, 255, 400ms, Ease.linear);       // giá hiện dần, chồng 200 ms
  tl_cue(t, 1);                                  // .call(() => confetti.play())
  tl_wait(t, 3000ms);
  tl_play(t);
}
function update(dt: time) {
  tl_step(dt);
  #tieu_de.y = tl_val(0);
  #gia.alpha = tl_val(1);
  if (tl_poll() == 1) { /* bật confetti */ }
}
```

## Chi phí (192x64)

Cảnh thử `timeline-seq.dom` (8 tween, 1 cue, 1 timeline lồng): 932 bước/khung tb, 1009 tối đa.
4 tween chạy cùng lúc 876; 16 tween nối tiếp (1 đang chạy) 1238 (~60 bước mỗi tween đang chờ/đã xong, ~200 mỗi tween đang chạy).
Thêm vào `.pdom`: ~10,8 KB (gồm `lumix/ease`). Bước đo bằng `packages/TESTS/run.py` trên runtime host (`rt_script`, mỗi nút cây một bước, trần 3000/khung). Card (`.dpv`) đếm theo bước nhảy lùi, lời gọi, syscall nên rẻ hơn nhiều.
