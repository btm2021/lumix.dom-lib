# lumix.dom-lib

Năm lib hệ thống của Lumix: phần chạm card hoặc dữ liệu thật mà khối mẫu không tự làm được. Viền, nền, hiệu ứng, chữ diễn là việc của
khối trong `lumix.ads-factory`, không nằm ở đây. `lumix/base` và `lumix/qr` đi kèm trình dịch (`lumix.compiler-runtime/dom/packages`).

| Lib | Tiền tố | Việc |
|---|---|---|
| [`lumix/time`](packages/lumix/time/README.md) | `t_` | giờ, ngày, âm lịch, đếm ngược |
| [`lumix/board`](packages/lumix/board/README.md) | `b_` | cấu hình và trạng thái card |
| [`lumix/data`](packages/lumix/data/README.md) | `d_` | lấy số từ web, định dạng kiểu Việt Nam, quá hạn, lịch sử |
| [`lumix/interact`](packages/lumix/interact/README.md) | `i_` | bình chọn, quay số, phím |
| [`lumix/game`](packages/lumix/game/README.md) | `g_` | game chạy trên card |

Luật viết lib và dạng `lumix.json`: [`HOP-DONG.md`](HOP-DONG.md). Test: `python3 -B test.py` (cần `lumix.compiler-runtime` cạnh repo, hoặc `LUMIX_CR`).

`out_date/`: kho cũ (1.276 gói, công cụ, danh mục), ngừng dùng từ 28/12/2026. Chỉ để tra cứu, trình dịch không đọc.
