# lumix/slide 2.0.0 (chưa nướng được)

Bản trình chiếu dựa trên `program`: mỗi slide là một `<program>`, chuyển cảnh bằng track `enter`/`exit` (`index.dcss`), gói chỉ thêm giữ giờ, tạm dừng, next/prev/goto, chấm vị trí. `sample.dom` là mẫu dùng.
Chờ (lỗi thật ngày 12/12/2026): scene có script và nhiều program ("scene có script chỉ được một <program> (chưa hỗ trợ nhiều)"); `on("enter:id")` ("loại sự kiện 'enter' không có"); `go()` ("không có hàm 'go'"); `scene.program` ("không có phần tử id 'scene'"); id program dùng được như giá trị enum để gói nhận `p: Prog`; sự kiện trong module (hoặc scene chuyển tiếp như `slide_enter(k)`); tham số `el[]`.
