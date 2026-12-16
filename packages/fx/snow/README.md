# fx/snow 1.0.0

Tuyết rơi lắc ngang theo hình sin, ba lớp xa gần (gần: bông 2x2, sáng, lắc rộng), có gió ngang. Lớp phủ, không xoá nền.
Dùng: `setup(cv.w, cv.h, count, c, windv)`, `step(dt)`, `paint()`.
Tham số: `count` 1..64 (20), `c` màu bông gần (#ffffff), `windv` -10..10 (0; dương là sang phải).
Chi phí đo (192x64, 20 bông): 2371 bước/khung tb, 2527 tối đa, gồm `clear()` 776; thêm 3,3 KB vào `.pdom`.
