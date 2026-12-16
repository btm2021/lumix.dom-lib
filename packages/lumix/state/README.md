# lumix/state 0.1.0

Máy trạng thái nhỏ có hẹn giờ trong một scene (máy trạng thái của cả scene là `<program>`, doc 10 mục 4; gói này cho từng phần:
hàng giá nhấp nháy rồi nghỉ, một ván game). Trạng thái là số: truyền `int(TrangThai.x)`, so `sm_state(m) == int(TrangThai.x)`
(enum không chung được giữa gói và scene). Tối đa 4 máy. Không callback: scene phản ứng với `sm_entered`/`sm_is` sau `sm_step`.
Chạy được trên card: cảnh thử dịch ra `.dpv` bằng `lumix.compiler-runtime/v2/tools/dpvm.py compile` (17/12/2026). Không dùng `el`, chuỗi qua hàm, `sys/`, native.

## API

| Hàm | Ý nghĩa |
|---|---|
| `sm_new(s0): int` | máy mới ở trạng thái s0 |
| `sm_go(m, s)` | sang s ngay (bỏ hẹn giờ của trạng thái cũ; sang chính nó = bắt đầu lại) |
| `sm_after(m, ms: time, s)` | ở trạng thái hiện tại, sau ms (tính từ lúc vào) thì sang s |
| `sm_step(dt)` | một lần mỗi khung; phần thời gian dư chuyển sang trạng thái mới |
| `sm_state`, `sm_prev`, `sm_is(m, s)`, `sm_entered(m)`, `sm_ms`, `sm_count` | hiện tại; trước đó; so; vừa vào (một bước: `sm_go` tính từ `sm_step` kế); ms trong trạng thái; số lần chuyển |

## Ví dụ

```
enum Den { xanh, vang, red }
let m = 0;
function init() { m = sm_new(int(Den.xanh)); }
function update(dt: time) {
  sm_step(dt);
  if (sm_entered(m) && sm_is(m, int(Den.xanh))) { sm_after(m, 1500ms, int(Den.vang)); }
  if (sm_entered(m) && sm_is(m, int(Den.vang))) { sm_after(m, 500ms, int(Den.red)); }
  if (sm_entered(m) && sm_is(m, int(Den.red))) { sm_after(m, 1000ms, int(Den.xanh)); }
}
```

## Chi phí (192x64)

`sm_step` với 2 máy: 123 bước/khung tb, 195 tối đa. Cảnh thử `state-light.dom`: 266 tb, 445 tối đa. Thêm vào `.pdom`: ~1,9 KB.
Bước đo bằng `packages/TESTS/run.py` trên runtime host (`rt_script`, mỗi nút cây một bước, trần 3000/khung). Card (`.dpv`) đếm theo bước nhảy lùi, lời gọi, syscall nên rẻ hơn nhiều.
