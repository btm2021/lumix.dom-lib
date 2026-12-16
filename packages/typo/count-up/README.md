# typo/count-up 1.0.0

Số chạy từ giá trị này tới giá trị kia, chậm dần ở cuối (ease-out bậc ba), ghi vào phần tử chữ dạng số trần hoặc có dấu chấm nghìn (`vnd`). Chỉ ghi lại chữ khi số đổi.
Hàm: `countup_start(e, from, to, ms, Fmt.plain|Fmt.vnd)` → khe 0..3, `countup_step(dt)`, `countup_done(khe)`, `countup_value(khe)`, `countup_restart(khe)`.
Tiền tố/đơn vị ("VND") đặt ở phần tử riêng: hàm chưa nhận tham số chuỗi.
Chi phí đo (2 bộ đếm): 127 bước/khung tb, 183 tối đa.
