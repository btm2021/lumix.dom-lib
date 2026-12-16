# clock/digital 1.0.0

Đồng hồ số HH:MM hoặc HH:MM:SS, dấu hai chấm nhấp nháy tuỳ chọn, dòng ngày tuỳ chọn ("T6 11/12/2026", "CN" là chủ nhật). Đọc giờ card qua `sys/util` (`clock date weekday`, native 64–66); "--:--" khi card chưa có giờ.
Hàm: `clock_setup(e, seconds, blinkv)`, `clock_date(d, withWeekday)`, `clock_tick()` (gọi trong `update`).
Chi phí đo: 13 bước/khung tb, 70 tối đa (chỉ ghi chữ khi đổi giây).
