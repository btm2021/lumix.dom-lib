# lumix/text 0.1.0

Chữ động. Hai loại: (1) chữ trên canvas tách từng chữ: vào từng chữ (drop, rise, slide, fade, bounce, type), lặp (wave, jump, rainbow, breathe, gradient), ra (fall, up, fadeout, untype), con trỏ gõ phím; (2) chữ dữ liệu sống (phần tử `text`): card chỉ cho đổi alpha/màu/nội dung nên chỉ có nhịp thở (`tx_breathe_a`), đổi màu (`tx_hue`, `tx_blend`), đếm số nhảy (`tx_count`, kết hợp `vnd()`); không xoay, không scale, không dời chữ (card chưa dời được text).

## API

- `TX_NONE`
- `TX_DROP`
- `TX_RISE`
- `TX_SLIDE`
- `TX_FADE`
- `TX_BOUNCE`
- `TX_TYPE`
- `TX_WAVE`
- `TX_JUMP`
- `TX_RAINBOW`
- `TX_BREATHE`
- `TX_GRADIENT`
- `TX_FALL`
- `TX_UP`
- `TX_FADEOUT`
- `TX_UNTYPE`
- `tx_start(nl: int, inv: int, loopv: int, stagger: time, ms: time)`
- `tx_shape(d: int, a: int, period: time)`
- `tx_out(outv: int, ms: time)`
- `tx_gone(): bool`
- `tx_step(dt: time)`
- `tx_on(i: int): bool`
- `tx_dx(i: int): int`
- `tx_dy(i: int): int`
- `tx_col(i: int, ca: color, cb: color): color`
- `tx_cursor(): int`
- `tx_cursor_on(): bool`
- `tx_breathe_a(lo: int): int`
- `tx_hue(): color`
- `tx_blend(ca: color, cb: color): color`
- `tx_count_start(a: int, b: int, ms: time)`
- `tx_count(): int`
- `tx_count_done(): bool`
- `tx_count_dy(): int`

Tham số (lumix.json): `in` none|drop|rise|slide|fade|bounce|type (1) hiệu ứng vào, `loop` none|wave|jump|rainbow|breathe|gradient (0) hiệu ứng lặp, `stagger` 0..1000 (60) lệch giữa hai chữ (ms), `ms` 50..5000 (400) thời gian vào một chữ (ms), `dist` 1..64 (12) quãng bay (px), `amp` 1..16 (2) biên độ sóng / nảy (px), `period` 200..20000 (1200) chu kỳ lặp (ms).

## Ví dụ

```
<script for="cv" budget="12000">
import { tx_start, tx_step, tx_on, tx_dx, tx_dy, tx_col, TX_BOUNCE, TX_RAINBOW } from "lumix/text";
let s: str(32) = "GIA VANG HOM NAY";
function init() { tx_start(len(s), TX_BOUNCE, TX_RAINBOW, 60ms, 400ms); }
function update(dt: time) { tx_step(dt); }
function draw() {
  clear(#000000);
  let x = 48;
  for (i in 0..24) {
    if (i >= len(s)) { break; }
    let dy = tx_dy(i);
    let c = tx_col(i, #ffcc00, #ff4000);
    if (tx_on(i)) { text(x + tx_dx(i), 2 + dy, sub(s, i, 1), c); }
    x += text_width(sub(s, i, 1));
  }
}
</script>
```
Vòng vẽ phải phẳng (gán `dy`, `c` ra biến): board giới hạn lồng 32 mức tính cả hàm gọi. Font canvas là 5x7 ASCII: chữ có dấu vẽ thành "??".

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/lumix-text.dom`, 1000 khung 16 ms, đo 2026-12-17:

| | bước/khung tb | tối đa | khác |
|---|---|---|---|
| card (script VM .dpv) | 812 | 826 | 3006 lệnh/khung tb, 3313 tối đa; RAM VM 6880 B, display processor 23168 B |
| rt2 (run.py, fxplay) | 8056 | 9011 | .pdom cả cảnh 26241 B |

Card: so từng khung với rt2 bằng `vm_cmp`: IDENTICAL 16 s. Bước rt2 đếm mỗi nút cây nên lớn gấp 10–30 lần bước VM; trần rt2 3000 bước/khung, cảnh test đặt `budget` khi cần.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.

Ease dùng hàm cục bộ (smoothstep, ease-out bậc 3, nảy); chuyển sang `lumix/ease` / `lumix/tween` khi gói nền tảng có.
