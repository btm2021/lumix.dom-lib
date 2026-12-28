# typo/wave 1.0.0

Chữ nhấp nhô theo sóng sin chạy ngang. Mỗi chữ cái là một phần tử `<text>` riêng (span của `text-split: char` chưa với tới được từ script).
Hàm: `wave_add(e)` theo thứ tự đọc (tối đa 32), `wave_setup(a, period, spreadv)` (biên độ 1..8 px, chu kỳ ms, độ lệch pha giữa hai chữ 0..180°), `wave_step(dt)`, `wave_pause(p)`.
Chi phí đo (10 chữ): 236 bước/khung tb, 239 tối đa (~20 bước mỗi chữ).
