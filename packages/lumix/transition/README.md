# lumix/transition 0.1.0

Chuyển cảnh giữa hai trang: module trả SỐ (offset, alpha), cảnh ghi vào rect/img/text. Kiểu: fade, wipe 4 hướng, curtain, iris, blinds, dissolve, pixels, flip (nướng: co ngang bằng các dải che), push trái/phải. Mỗi lần chạy: nửa đầu che trang cũ, `tr_mid()` đúng một khung để đổi nội dung, nửa sau mở trang mới. Ô che là rect đen có sẵn trong cảnh (≤ 64 ô, `tr_setup(w,h,cols,rows)`).

## API

- `TR_FADE`
- `TR_WIPE_LEFT`
- `TR_WIPE_RIGHT`
- `TR_WIPE_UP`
- `TR_WIPE_DOWN`
- `TR_CURTAIN`
- `TR_IRIS`
- `TR_BLINDS`
- `TR_DISSOLVE`
- `TR_PIXELS`
- `TR_FLIP`
- `TR_PUSH_LEFT`
- `TR_PUSH_RIGHT`
- `tr_setup(w: int, h: int, c: int, r: int)`
- `tr_start(k: int, ms: time)`
- `tr_step(dt: time)`
- `tr_busy(): bool`
- `tr_mid(): bool`
- `tr_x(s: int): int`
- `tr_y(s: int): int`
- `tr_a(s: int): int`
- `tr_strip_x(r: int): int`
- `tr_cell_a(i: int): int`
- `tr_push(layer: int): int`

Tham số (lumix.json): `kind` fade|wipe_left|wipe_right|wipe_up|wipe_down|curtain|iris|blinds|dissolve|pixels|flip|push_left|push_right (1) kiểu, `ms` 50..5000 (400) thời gian mỗi nửa (ms), `cols` 1..64 (8) số cột ô, `rows` 1..64 (4) số hàng ô / dải.

## Ví dụ

```
import { tr_setup, tr_start, tr_step, tr_mid, tr_x, tr_a, tr_cell_a, TR_DISSOLVE } from "lumix/transition";
function init() { tr_setup(192, 64, 8, 4); tr_start(TR_DISSOLVE, 400ms); }
function update(dt: time) {
  tr_step(dt);
  if (tr_mid()) { pa.alpha = 0; pb.alpha = 255; }      // đổi trang khi bị che kín
  c0.alpha = tr_cell_a(0);  /* ... c31 */  f0.x = tr_x(0); f0.alpha = tr_a(0);
}
```

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/lumix-transition.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 50 | 50 | 916 lệnh/khung tb, 1595 tối đa; RAM VM 1768 B, display processor 5200 B |
| rt2 (run.py, fxplay) | 1738 | 2952 | .pdom cả cảnh 14854 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.

Ease dùng hàm cục bộ (smoothstep, ease-out bậc 3, nảy); chuyển sang `lumix/ease` / `lumix/tween` khi gói nền tảng có.
