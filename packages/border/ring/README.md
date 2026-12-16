# border/ring 2.0.0

2.0.0: lõi chung của viền: bảng `Glow` 8 màu × 8 mức (hằng, gamma 1.6), khung, vạch chạy quanh viền, toạ độ một điểm trên viền.

## API

- `Glow`
- `glow(g: int, l: int): color`
- `ring_len(w: int, h: int): int`
- `ring_frame(w: int, h: int, t: int, g: int, l: int)`
- `ring_dashes(w: int, h: int, t: int, o: int, dash: int, period: int, g: int, l: int)`
- `ring_xy(w: int, h: int, s: int, p: int, y: bool): int`

## Chi phí (192x64)

Không dùng trực tiếp trong cảnh; chi phí nằm trong các gói viền.

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng màu sinh sẵn, chọn bằng enum), canvas đen đục, vẽ lại cả tranh hoặc xoá vị trí cũ (buffer VM rỗng mỗi lần `draw()`), `draw()` chỉ chạy lại khi pha đổi.
