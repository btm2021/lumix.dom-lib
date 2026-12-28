# lumix/interact 1.0.0

Bình chọn tới 8 mục, quay thưởng, máy trạng thái có hẹn giờ, đếm và báo sự kiện ra ngoài.

## Dùng
Gọi `i_step(dt)` một lần mỗi khung trong `update()`. Các hàm đọc không ghi gì, dùng được trong `draw()`.

- Bình chọn: `i_poll(n)`, `i_vote(k)` / `i_add(k, n)` (k từ 0), `i_pct(k)` (tổng luôn 100, 0 hết khi chưa có phiếu), `i_lead()` (-1 khi chưa có; bằng nhau lấy số nhỏ), `i_bar(k)` 0..1000 chạy mượt.
- Quay thưởng: `i_raffle(n, hạt)` (n <= 999), `i_spin(2s)` trả số trúng và cho vòng quay chậm dần; `i_wheel()` là số đang hiện, `i_winner()` khác 0 khi đã dừng, `i_landed()` đúng một khung. Không trùng cho tới lần `i_raffle` sau. Hết số hoặc đang quay: 0.
- Trạng thái: `i_goto(s)`, `i_after(300ms, s)` (một hẹn giờ), `i_state()`, `i_entered()`.
- Báo ra ngoài: `i_report("vote", 2)` gọi `emit` tối đa 1 lần / 500 ms (`i_rate`, >= 250 ms). Chỉ một báo cáo được chờ: cái mới thay cái cũ, nên đừng dùng nó để truyền từng phiếu; hãy báo tổng.

## Giới hạn
- **Card không có cảm ứng**: đầu vào là phím 1..10, lệnh, dữ liệu.
- **Card không lưu gì qua lần khởi động**: phiếu và danh sách số đã trúng mất khi tắt hoặc đổi cảnh.
- Mỗi script là một bản riêng: trường `{phieu}`, `{pc1}`..`{pc8}`, `{dan_dau}`, `{so_quay}`, `{so_con}` chỉ có số trong script đang giữ cuộc bình chọn / quay, nơi khác hiện `--`.
- Cùng hạt giống và cùng thứ tự phím thì ra cùng kết quả; muốn mỗi lần khác thì truyền hạt từ giờ hoặc dữ liệu. `rand` dùng chung trong một script.

Cảnh thử `test.dom`: k1..k4 bầu, ok quay, tự chạy khi 3 giây không bấm.
