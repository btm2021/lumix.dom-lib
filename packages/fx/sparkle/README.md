# fx/sparkle 1.0.0

Đốm lấp lánh hiện ở chỗ ngẫu nhiên, sáng dần rồi tắt; lúc sáng nhất mọc hình chữ thập. Lớp phủ, không xoá nền.
Dùng: `setup(cv.w, cv.h, count, c, ms)`, `step(dt)`, `paint()`.
Tham số: `count` 1..48 (16), `c` màu (#fff2a0), `ms` tuổi trung bình một đốm 200..5000 (900).
Chi phí đo (192x64, 16 đốm): 2317 bước/khung tb, 2595 tối đa, gồm `clear()` 776; thêm 3,0 KB.
