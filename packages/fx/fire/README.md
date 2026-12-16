# fx/fire 1.0.0

Lửa bốc từ mép dưới: trường nhiệt một chiều (mỗi cột `cell` px), làm mượt với cột bên cạnh mỗi 40 ms, mỗi cột tô bốn dải (nền, đỏ, cam, vàng).
Hiệu ứng này **tô mọi điểm ảnh** của canvas (là nền, không phải lớp phủ): không cần `clear()`.
Dùng: `setup(cv.w, cv.h, height, cell, c)`, `step(dt)`, `paint()`.
Tham số: `height` % chiều cao 10..100 (75), `cell` bề rộng cột 4..16 (12; nhỏ hơn thì mịn hơn nhưng tốn hơn, cell 8 vượt 3000 bước), `c` màu nền (#000000).
Chi phí đo (192x64, cell 12): 898 bước/khung tb, 2679 tối đa (khung nhiệt đổi); thêm 2,6 KB.
