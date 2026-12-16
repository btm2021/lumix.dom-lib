# clock/countdown 1.0.0

Đếm ngược tới một giờ trong ngày (lặp mỗi ngày hoặc một lần) hoặc tới một ngày giờ (ví dụ Tết): "HH:MM:SS", "MM:SS" khi dưới một giờ, "67N 14:00:00" khi còn nhiều ngày. Số ngày tính bằng thuật toán lịch nguyên (đúng qua tháng, năm nhuận).
Hàm: `countdown_setup(e, giây_trong_ngày, repeat)` / `countdown_to_date(e, yyyymmdd, giây)` → khe 0..3, `countdown_tick()`, `countdown_left(khe)`, `countdown_done(khe)`. Native 64, 65.
Chi phí đo (2 khe): 16 bước/khung tb, 266 tối đa (khung đổi giây).
