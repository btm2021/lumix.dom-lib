# Cân vành hết chao

Bánh xe xoay, chao ngang so với má đo cố định rồi về tâm sau thao tác, giữ kết quả và đổi bánh ở cuối vòng 30 giây. Ba tông tĩnh 0–2. Canvas đục, đặt dưới chữ. Đứng riêng: `setup(w,h,tint)`, `step(dt)`, `paint()`. Ghép cùng dụng cụ trên **một** canvas: `wheel_setup(w,h,cx,cy,r,tint)`, `wheel_paint(t)` trước lớp dụng cụ. `t` là ms; r từ 10 đến 40. Giữ khoảng trống hai bên 8 px và bên dưới 14 px khi đứng giữa giá.

Cảnh thử cùng tên trong `packages/TESTS/scenes`. Chi phí do `lf fx check` đo.
