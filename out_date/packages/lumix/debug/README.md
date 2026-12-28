# lumix/debug 0.1.0

Lớp phủ xem trước cho Studio và test: fps và khung lâu nhất trong giây vừa qua, lưới điểm ảnh, viền hộp, dấu chữ thập. Màu cố định họ tím hồng để không lẫn với nội dung.

API:
- `dbg_step(dt)` trong `update()`; `dbg_fps()`, `dbg_worst()` (ms)
- vẽ (trong `draw()`): `dbg_grid(w, h, step)` (gọi đầu tiên), `dbg_box(x, y, w, h)`, `dbg_cross(x, y)`, `dbg_hud(x, y)` (chữ: gọi sau mọi fill)

Không vào bản phát hành: đặt mọi lời gọi dưới hằng lúc dịch:
```
const DEBUG = true;   // false khi phát hành
function draw() { clear(#000000); if (DEBUG) { dbg_grid(192, 64, 16); } …; if (DEBUG) { dbg_hud(110, 2); } }
```
Đo: `DEBUG = false` thì `.dpv` (card) bỏ hẳn lớp phủ (808 B xuống 404 B); `.pdom` của `prepare.py` vẫn mang mã (4929 B cả hai: chưa bỏ nhánh chết), nên bản phát hành cũng nên bỏ `import`. Số bước/khung không hiện được: chưa có hàm có sẵn đọc bộ đếm bước (báo cáo l174).

Chi phí (host): `dbg_grid` 16 px trên 192x64 ~300 bước, `dbg_hud` ~70. Cảnh thử `debug-overlay.dom`: tb 249, tối đa 1400.
