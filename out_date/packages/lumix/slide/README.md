# lumix/slide 2.0.0

2.0.0: trình chiếu chạy được trên card. Module giữ trạng thái (slide hiện tại, tiến độ chuyển, giữ, tự chạy, nhịp) và trả SỐ cho từng slide; cảnh ghi vào phần tử: rect/img dời bằng `slide_x/y`, text mờ chéo bằng `slide_a` (card không dời text), chấm `slide_dot_a`, parallax `slide_par(k, %)`, lớp trôi `slide_drift`, băng chuyền `slide_car`, Ken Burns chỉ lia (`slide_kb`; phóng to cần compiler nướng khung), theo nhịp `slide_bpm(bpm, beats)` + `slide_beat()`. 1.0.0 (`slide_add(e, k)`) dùng handle phần tử, card không chạy được.

## API

- `Dir`
- `slide_setup(n: int, w: int, h: int, d: Dir, holdms: time, movems: time)`
- `slide_hold(k: int, ms: time)`
- `slide_bpm(bpm: int, beats: int)`
- `slide_next()`
- `slide_prev()`
- `slide_goto(k: int)`
- `slide_pause(p: bool)`
- `slide_current(): int`
- `slide_step(dt: time)`
- `slide_x(k: int): int`
- `slide_y(k: int): int`
- `slide_a(k: int): int`
- `slide_par(k: int, pct: int): int`
- `slide_drift(pct: int, wrap: int): int`
- `slide_car(k: int): int`
- `slide_kb(k: int, range: int): int`
- `slide_dot_a(k: int): int`
- `slide_beat(): int`

Tham số (lumix.json): `n` 1..8 (3) số slide, `dir` left|right|up|down (0) hướng, `hold` 100..600000 (2000) giữ mỗi slide (ms), `move` 100..5000 (400) thời gian chuyển (ms).

## Ví dụ

```
import { slide_setup, slide_step, slide_x, slide_a, slide_dot_a, Dir } from "lumix/slide";
function init() { slide_setup(3, 192, 64, Dir.left, 2s, 400ms); }
function update(dt: time) {
  slide_step(dt);
  d0.x = slide_x(0); d1.x = slide_x(1); d2.x = slide_x(2);
  s0.alpha = slide_a(0); s1.alpha = slide_a(1); s2.alpha = slide_a(2);
  o0.alpha = slide_dot_a(0); o1.alpha = slide_dot_a(1); o2.alpha = slide_dot_a(2);
}
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/slide.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 3 | 11 | 413 lệnh/khung tb, 597 tối đa; RAM VM 1680 B, display processor 3264 B |
| rt2 (run.py, fxplay) | 864 | 1294 | .pdom cả cảnh 10523 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
