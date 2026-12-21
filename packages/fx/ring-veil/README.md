# fx/ring-veil 0.1.0

Màn che hình tròn mở ra từ một điểm: các dải che (mỗi dải một hộp nền) lùi dần theo mép một vòng tròn lớn dần (ease-out), mép vòng có dải chấm sáng chạy theo. Không dùng canvas nên chữ và ảnh bên dưới giữ nguyên, chữ vẫn là một phần tử `<text>` của ô. Hai nhóm độc lập (0 và 1): một nhóm vòng lớn một lần, một nhóm vòng nhỏ lặp.

## API

- `ringveil_strip(g: int, e: el)`: thêm dải che vào nhóm g (0..1), tối đa 16, theo thứ tự từ trên xuống; hộp rộng, có màu nền.
- `ringveil_dot(g: int, e: el)`: thêm chấm mép vòng (hộp 2x2), tối đa 16.
- `ringveil_origin(g, cx, cy, rowh, rx, rw, side)`: tâm vòng, cao mỗi dải, mép trái và bề rộng chung của các dải, `side` 1 = phần che nằm bên trái vòng (tâm ở bên phải), 0 = bên phải. Chấm mép vòng chạy trên đúng các hàng của dải.
- `ringveil_timing(g, delay, grow, period, offset, rmax, mist)`: mili giây; vòng bắt đầu ở `offset + delay` mỗi chu kỳ, lớn trong `grow` tới bán kính `rmax`, rồi 300 ms cuối chu kỳ màn che mờ trở lại; `mist` 0..255 là độ đục của màn che trước khi vòng tới.
- `ringveil_step(dt: time)`: gọi mỗi khung. Đồng hồ trong gói chạy vòng 30 s.

Cần gọi `origin` và `timing` sau khi đã thêm dải và chấm.

## Ví dụ

Xem cảnh thử `packages/TESTS/scenes/fx-ring-veil.dom`.

## Card

Bước VM tối đa/khung khoảng 120 (cảnh thử). Dải che được cắt bằng cửa sổ cắt sống (`clip_x`, `clip_w`): cần runtime card có cờ `DP_HF_CLIP` (flux 1.7.5 trở lên). Màu dải che nên bằng màu nền bên dưới.
