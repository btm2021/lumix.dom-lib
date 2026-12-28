# typo/quet-nuoc-lo-chu

Wipe-reveals text by widening its clip window from the left with ease-out, then holds until the loop restarts.

Kiểu `typo`. Dùng: `quetnuoclochu_add(el)` cho mỗi phần tử chữ (tối đa 8), `quetnuoclochu_setup(period, dur_ms, width)` một lần từ `init()`, `quetnuoclochu_step(dt)` từ `update()`.

Chi phí card: một `clip_x`/`clip_w` mỗi phần tử mỗi khung; không cấp phát. Cần runtime có cửa sổ cắt sống (`clip_w`, flux 1.7.5).
