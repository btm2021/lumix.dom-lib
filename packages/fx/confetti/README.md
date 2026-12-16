# fx/confetti 1.0.0

Giấy màu rơi có trọng lực, lực cản (tốc độ trần), cú hất ngang ngẫu nhiên, lật 2x1/1x2 theo nhịp riêng mỗi mảnh; sáu màu.
Lớp phủ, không xoá nền. Dùng: `setup(cv.w, cv.h, count, speed)`, `step(dt)`, `paint()`.
Tham số: `count` 1..48 (20), `speed` 1..10 (4).
Chi phí đo (192x64, 20 mảnh): 2289 bước/khung tb, 2479 tối đa, gồm `clear()` 776; thêm 3,6 KB.
