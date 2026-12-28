# BACKLOG: ý tưởng gói chưa có

Ý tưởng gói nhẹ, chạy trên card (≤ 3000 bước/khung, càng ít càng tốt), chưa có trong `catalog.json`. Viết theo [`AGENTS.md`](AGENTS.md).
Không làm gói hạt trùng `<particles preset>` (mưa, tuyết, pháo giấy, lửa, sao, bong bóng…): runtime vẽ sẵn, 0 bước script.

## Quy ước nhận việc

1. Chọn một dòng `- [ ]`. Kiểm chưa ai nộp: `git ls-remote --heads origin 'submit/*'` không có `<loại>-<tên>-` của dòng đó,
   và `catalog.json` chưa có tên đó.
2. Trong **nhánh nộp**, sửa đúng dòng đó thành ``- [~] `<loại>/<tên>` mô tả (đang làm: <publisher>)``. Reviewer chỉ cho đổi dòng
   có `<loại>/<tên>` của gói trong nhánh; đổi dòng khác là bị loại.
3. Gói đạt: reviewer tự đổi dòng thành `- [x] … (xong: <publisher>, <bản>)`. Gói bị loại: dòng giữ nguyên trên `main`, ai cũng
   nhận lại được.
4. Làm gói khác tên dòng gợi ý, hoặc ý tưởng ngoài danh sách: cứ làm, không sửa `BACKLOG.md`.

## bg (nền)

- [ ] `bg/rays` tia sáng toả từ tâm, xoay chậm (chỉ đổi bảng màu theo góc, không vẽ lại hình)
- [ ] `bg/dot-wave` lưới chấm tròn 2 px nhấp nhô độ sáng theo sóng sin chạy ngang
- [ ] `bg/tile-flip` ô vuông 8x8 lần lượt lật sang màu kế trong bộ màu, nhịp chậm
- [ ] `bg/neon-grid` lưới phối cảnh kiểu synthwave chạy về chân trời, mặt trời nửa vòng
- [ ] `bg/dunes` ba lớp đồi cát/núi trôi parallax với tốc độ khác nhau
- [ ] `bg/vignette` viền tối thở nhẹ quanh tấm, giữa trong suốt kiểu đèn sân khấu (canvas đục: màu nền tham số)
- [ ] `bg/flag-vn` cờ đỏ sao vàng bay nhẹ (dải sáng chạy qua nền đỏ), cho lễ Quốc khánh
- [ ] `bg/bricks` tường gạch, một dải sáng quét chéo chậm
- [ ] `bg/zigzag` sọc zíc zắc chạy ngang, 2–3 màu
- [ ] `bg/tet-pattern` hoa văn Tết (mai/đào dạng điểm ảnh) trên nền đỏ, vài bông lấp lánh

## fx (hiệu ứng, canvas)

- [ ] `fx/radar` vạch quét radar quay, chấm sáng hiện rồi tắt dần
- [ ] `fx/heartbeat` đường nhịp tim chạy ngang, đỉnh sáng
- [ ] `fx/equalizer` cột nhạc nhảy (giả lập, có hạt rand) với đỉnh rơi chậm
- [ ] `fx/pulse-ring` vòng sóng toả ra từ một điểm, mờ dần, lặp
- [ ] `fx/arrow-flow` dãy mũi tên chạy về một hướng (chỉ đường, mời vào)
- [ ] `fx/loading-dots` ba chấm nảy lần lượt kiểu đang tải
- [ ] `fx/glint` vệt lóe sáng chéo lướt qua một vùng (đặt dưới logo/giá)
- [ ] `fx/coin-spin` đồng xu xoay giả 3D (đổi bề rộng hình elip theo sin)
- [ ] `fx/progress-bar` thanh tiến độ chạy theo chu kỳ, có vệt sáng ở đầu
- [ ] `fx/bokeh-rise` đốm tròn mờ to nhỏ trôi lên chậm (khác preset bubbles: đốm đặc, màu ấm)

## typo (hiệu ứng chữ)

- [ ] `typo/flash` chữ chớp trắng một lần rồi về màu gốc khi xuất hiện
- [ ] `typo/scramble` ký tự ngẫu nhiên rồi chốt dần thành chữ thật (một phần tử chữ động)
- [ ] `typo/split-reveal` nửa trái và nửa phải của từ trượt vào gặp nhau
- [ ] `typo/neon-flicker` chập chờn như đèn neon hỏng, rồi sáng ổn định
- [ ] `typo/stamp` đóng dấu: hiện mạnh, rung 1–2 px một lần
- [ ] `typo/heartbeat` đập hai nhịp sáng/tối như tim, nghỉ, lặp
- [ ] `typo/rise-fade` từng chữ bay lên và mờ dần lần lượt, rồi vào lại
- [ ] `typo/price-tick` giá đổi có màu xanh (tăng) / đỏ (giảm) và mũi tên, về màu gốc sau 1 s
- [ ] `typo/ticker-swap` đổi giữa 2–4 câu bằng trượt dọc (câu cũ lên, câu mới vào từ dưới)
- [ ] `typo/letter-glow` một ký tự sáng chạy dọc từ trái sang phải

## border (viền)

- [x] `border/dash-march` viền nét đứt chạy quanh tấm (kiểu vùng chọn) (xong: lumix, 0.1.0)
- [x] `border/double-line` hai viền lồng nhau chạy ngược chiều nhau (xong: lumix, 0.1.0)
- [x] `border/sparkle-edge` lấp lánh ngẫu nhiên dọc viền (xong: lumix, 0.1.0)
- [x] `border/neon-tube` viền neon sáng dịu, thỉnh thoảng chập chờn (xong: lumix, 0.1.0)
- [x] `border/ticks` vạch như thước chạy dọc cạnh trên/dưới (xong: lumix, 0.1.0)

## clock (đồng hồ)

- [ ] `clock/binary` đồng hồ nhị phân (cột chấm giờ/phút/giây)
- [ ] `clock/words-vn` giờ bằng chữ tiếng Việt: "Tám giờ mười lăm"
- [ ] `clock/day-bar` thanh tiến độ trong ngày (giờ mở cửa → đóng cửa)
- [ ] `clock/pomodoro` đếm 25/5 phút với vòng tiến độ
- [ ] `clock/sun-arc` mặt trời/trăng đi trên cung trời theo giờ thật
