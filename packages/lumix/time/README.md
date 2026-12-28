# lumix/time

Đồng hồ card (`sys/clock`). Chưa có giờ: số trả -1, chữ hiện `--`, `t_ok()` false. Tính bằng số nguyên, dùng cho 2024-2099.

Trường: `{gio} {gio12} {buoi} {phut} {giay} {ngay} {thang} {nam} {thu} {am_ngay} {am_thang}`.

- Giờ, lịch: `t_ok t_hour t_hour12 t_weekday t_min t_sec t_day t_month t_year`.
- Âm lịch: `t_lunar_ok t_lunar_day t_lunar_month t_lunar_leap`. Bảng nằm trong firmware, chỉ 2024-2050; ngoài khoảng đó hiện `--`. Máy giả lập không có bảng này.
- Kim giây êm: `t_ms(int(dt))`, gọi đúng một lần mỗi `update`; trả 0 cho tới lần giây đổi đầu tiên.
- Tới một ngày giờ: `t_left_days(y, mo, d, h, mi)`, `t_left_secs(...)` rồi `t_hh t_mm t_ss`; `t_done(...)`.
- Tới một giờ hằng ngày: `t_until(h, mi)` (giây), cũng tách bằng `t_hh t_mm t_ss`.
- Mở cửa: `t_open(h1, m1, h2, m2)`, `[h1:m1, h2:m2)`, qua đêm được; hai mốc trùng nhau là mở cả ngày.
- Phép tính thuần (ngày `yyyymmdd`, giờ là giây trong ngày): `t_day_no t_diff_days t_diff_secs t_reached t_within`.

Trạng thái (mỗi script một bản): bộ theo giây của `t_ms`, ảnh chụp ngày giờ của đếm ngược.

Thử: `python3 -B test.py <thư mục tạm>`.

Hàm không trả được chữ (ngôn ngữ cấm), nên ghép chữ ở script gọi; biểu thức của từng trường nằm trong `lumix.json`.
