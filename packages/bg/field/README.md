# bg/field 0.1.0

Lõi chung của nền sinh sẵn (plasma, waves, fire, gradient-shift): lưới ô ≤ 768, bảng màu 16 hằng cho mỗi `Pal`, tô mỗi hàng bằng ít `fill` nhất (gộp ô cùng màu), pha lượng tử hoá để `draw()` chạy tối đa 25 lần/s.

## API

- `Pal`
- `field_col(p: int, k: int): color`
- `field_grid(w: int, h: int, cw: int, ch: int): int`
- `field_cols(): int`
- `field_rows(): int`
- `field_cw(): int`
- `field_ch(): int`
- `field_cx(i: int): int`
- `field_cy(i: int): int`
- `field_px(i: int): int`
- `field_py(i: int): int`
- `field_set(i: int, val: int)`
- `field_speed(period: int)`
- `field_step(dt: time)`
- `field_paint(p: int)`

## Chi phí (192x64)

Không dùng trực tiếp trong cảnh; chi phí nằm trong các gói dùng nó.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
