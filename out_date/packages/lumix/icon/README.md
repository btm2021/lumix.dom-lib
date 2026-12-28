# lumix/icon 0.1.0

Icon pixel vuông 8, 12, 16 px cho bảng LED nhỏ: `sun cloud rain up down left right cart phone clock`. Hai màu: a (thân) và b (điểm nhấn: tia nắng, giọt mưa, bánh xe, nút điện thoại, kim đồng hồ). Vẽ trên canvas bằng các đoạn ngang, mỗi đoạn một `fill()`.

API (gọi trong `draw()`; màu là `Ink` của `lumix/shape`):
- `enum Icon { sun, cloud, rain, up, down, left, right, cart, phone, clock }`
- `icon8(x, y, i, a, b)`, `icon12(...)`, `icon16(...)`: góc trên trái ở (x, y)

Mỗi cỡ một hàm và một bảng: cảnh chỉ dùng `icon8` không mang bảng 12/16 (đo: .pdom chỉ `icon8` 3590 B, chỉ `icon16` 3780 B).

Ví dụ:
```
import { Icon, icon16 } from "lumix/icon";
import { Ink } from "lumix/shape";
function draw() { clear(#000000); icon16(4, 4, Icon.rain, Ink.gray, Ink.cyan); }
```

Sửa hình: hình nằm trong `gen.py` (ASCII, `#` màu a, `+` màu b; mũi tên và đồng hồ 12/16 vẽ bằng mã), chạy `python3 -I -B packages/lumix/icon/gen.py` để ghi lại bảng giữa hai dấu `GEN` của `index.djs`; `--show` in mọi hình.

Chi phí đo (host, 192x64, bước/icon): 8 px ~530, 12 px ~820, 16 px ~1010 (mỗi đoạn ~22 bước). Cảnh thử `icon-weather.dom` (7 icon, vẽ lại mỗi giây): tb 86, tối đa 5424 (`budget="8000"`).
Trên card (`.dpv`): **chưa dịch được**: `dpvm.py` đổ khi mảng có giá trị khởi tạo (`TypeError: 'int' object is not iterable`, `write_dpv`), lỗi của compiler, không phải của gói (báo cáo l174).
