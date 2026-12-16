# lumix/lifecycle 0.1.0

Đời của một component (banner, hàng giá, hiệu ứng): idle → enter → run → exit → done, mỗi pha có thời gian, chạy bằng
`lc_step(dt)`. Tối đa 8. Không callback: scene (hoặc gói component) đọc `lc_phase`, `lc_t`, `lc_alpha`, `lc_changed` mỗi khung.
Trên card `on("enter:id")` chưa dịch được (doc 10 mục 13); gói này là đường thay cho vào/ra trong một scene.
Chạy được trên card: cảnh thử dịch ra `.dpv` bằng `lumix.compiler-runtime/v2/tools/dpvm.py compile` (17/12/2026). Không dùng `el`, chuỗi qua hàm, `sys/`, native.

## Hợp đồng component

Gói component (ví dụ một hiệu ứng) xuất: `<tên>_start()`, `<tên>_stop()`, `<tên>_step(dt)` (gọi từ `update`), `<tên>_paint()`
(từ `draw` của canvas, nếu vẽ), `<tên>_duration(): int` (ms, -1 khi chạy tới lúc dừng). Component cần thời gian vào/ra thì lấy
một khe `lc_new` và theo pha của nó. `lumix.json` ghi các hàm này ở `register` như gói `fx/`, `border/` hiện có.

## API

| Hàm | Ý nghĩa |
|---|---|
| `enum Phase { idle, enter, run, exit, done }` | |
| `lc_new(enter: time, hold: time, exit: time): int` | `hold` 0 ms: chạy tới `lc_stop` |
| `lc_start(c)`, `lc_stop(c)`, `lc_loop(c, on)` | vào (bỏ pha 0 ms); ra ngay; xong thì vào lại |
| `lc_step(dt)` | một lần mỗi khung; một khung dài vượt được nhiều pha |
| `lc_phase(c)`, `lc_changed(c)`, `lc_ms(c)`, `lc_t(c)`, `lc_alpha(c)`, `lc_duration(c)` | pha; vừa đổi pha (một bước); ms và tiến độ Q16 trong pha; 0..255 (lên ở enter, 255 run, xuống ở exit); tổng ms |

## Ví dụ

```
let b = 0;
function init() { b = lc_new(400ms, 3000ms, 400ms); lc_loop(b, true); lc_start(b); }
function update(dt: time) {
  lc_step(dt);
  #banner.alpha = lc_alpha(b);
  if (lc_changed(b) && lc_phase(b) == Phase.enter) { /* đổi nội dung banner */ }
}
```

## Chi phí (192x64)

`lc_step` với 4 component: 330 bước/khung tb, 628 tối đa. Cảnh thử `lifecycle-banner.dom` (2 component lặp): 387 tb, 529 tối đa.
Thêm vào `.pdom`: ~3,2 KB. Bước đo bằng `packages/TESTS/run.py` trên runtime host (`rt_script`, mỗi nút cây một bước, trần 3000/khung). Card (`.dpv`) đếm theo bước nhảy lùi, lời gọi, syscall nên rẻ hơn nhiều.
