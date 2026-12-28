# CLAUDE.md

Kho 5 lib hệ thống (README.md). Quy tắc cho agent:

- Chỉ có `packages/lumix/{time,board,data,interact,game}`. Thêm lib thứ sáu: hỏi Bao. Không đặt `lumix/base`, `lumix/qr` ở đây.
- Không import, chép hay sửa gì trong `out_date/`.
- Luật hàm, trường, giá trị thiếu: `HOP-DONG.md`. Đổi trường trong `lumix.json` thì chạy thêm `lumix.ads-factory/engine/thu_song.py`.
- Trước khi báo xong: `python3 -B test.py` thoát 0. Không sửa test cho qua.
- Tài liệu tiếng Việt; code, commit tiếng Anh. Không bí mật trong repo.
