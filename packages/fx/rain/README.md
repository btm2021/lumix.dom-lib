# fx/rain 1.0.0

Mưa rơi trên `<canvas>`: giọt là vệt dọc, ba lớp xa gần (xa thì chậm, ngắn, tối). Lớp phủ: `paint()` không xoá nền, vẽ nền (bg/* hoặc `clear()`) trước.
Dùng: `setup(cv.w, cv.h, count, c, speed)` trong `init()`, `step(dt)` trong `update()`, `paint()` trong `draw()`.
Tham số: `count` 1..64 (32), `c` màu giọt gần (#66aaff), `speed` 1..10 (3).
Chi phí đo (192x64, 32 giọt): 2146 bước/khung tb, 2373 tối đa, gồm `clear()` 776; thêm 2,2 KB vào `.pdom`.
