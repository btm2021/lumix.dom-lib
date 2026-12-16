# typo/typewriter 1.0.0

Hiện chữ từng ký tự như máy đánh chữ, có con trỏ nhấp nháy tuỳ chọn. Không đổi chữ (ngôn ngữ chưa có cắt chuỗi): hộp cắt (`clip_w`) lớn dần mỗi ký tự, nên chữ phải **căn trái** và biết bề rộng ký tự (6 px với phông 5x7).
Hàm: `typewriter_start(e, chars, cwid, ms)` → khe 0..3, `typewriter_caret(khe, c)`, `typewriter_step(dt)` (gọi trong `update`), `typewriter_done(khe)`, `typewriter_restart(khe)`.
Chi phí đo (2 dòng + con trỏ): 108 bước/khung tb, 159 tối đa.
