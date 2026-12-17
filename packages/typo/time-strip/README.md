# typo/time-strip 0.1.0

Thanh thời lượng dưới tiêu đề rút dần từng đốt. Khi gần hết lượt hiển thị, màu chữ ấm lên rồi trở lại khi bắt đầu lượt mới. Không thay thế đồng hồ thời gian thực.

## API

- `timestrip_add(e: el)`
- `timestrip_setup(baseIn: color, accentIn: color, periodIn: time)`
- `timestrip_step(dt: time)`

Trong `init()`, gọi `timestrip_add` theo thứ tự đọc rồi `timestrip_setup`. Trong `update(dt)`, gọi `timestrip_step(dt)` một lần mỗi khung. Đăng ký tiêu đề trước, sau đó thêm 1–23 thanh chữ nhật theo thứ tự từ trái qua phải. Dùng khi cần biết một thông báo còn xuất hiện bao lâu. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `alpha`, `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `base` | `#ffdf68` | #RRGGBB | Màu chữ |
| `accent` | `#ff7048` | #RRGGBB | Màu nhấn |
| `period` | `9500` | 5000–30000 | Thời lượng hiển thị (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #141215"></div>
<div id="rl" rect="7,53,20,1" style="background: #a3bca2"></div>
<div id="rr" rect="165,53,20,1" style="background: #a3bca2"></div>
<div rect="0,46,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #a3bca2">Đếm nhịp hiển thị</text></div>
<div rect="8,10,176,26"><text id="offer" style="font-family: pixel16; text-align: center; color: #ffdf68">GIỜ VÀNG</text></div>
<div id="u0" rect="17,38,8,3" style="background: #65dcce"></div>
<div id="u1" rect="27,38,8,3" style="background: #65dcce"></div>
<div id="u2" rect="37,38,8,3" style="background: #65dcce"></div>
<div id="u3" rect="47,38,8,3" style="background: #65dcce"></div>
<div id="u4" rect="57,38,8,3" style="background: #65dcce"></div>
<div id="u5" rect="67,38,8,3" style="background: #65dcce"></div>
<div id="u6" rect="77,38,8,3" style="background: #65dcce"></div>
<div id="u7" rect="87,38,8,3" style="background: #65dcce"></div>
<div id="u8" rect="97,38,8,3" style="background: #65dcce"></div>
<div id="u9" rect="107,38,8,3" style="background: #65dcce"></div>
<div id="u10" rect="117,38,8,3" style="background: #65dcce"></div>
<div id="u11" rect="127,38,8,3" style="background: #65dcce"></div>
<div id="u12" rect="137,38,8,3" style="background: #65dcce"></div>
<div id="u13" rect="147,38,8,3" style="background: #65dcce"></div>
<div id="u14" rect="157,38,8,3" style="background: #65dcce"></div>
<div id="u15" rect="167,38,8,3" style="background: #65dcce"></div>
</scene>
<script seed="37">
import { timestrip_add, timestrip_setup, timestrip_step } from "typo/time-strip";
function init() {
  timestrip_add(#offer);
  timestrip_add(#u0);
  timestrip_add(#u1);
  timestrip_add(#u2);
  timestrip_add(#u3);
  timestrip_add(#u4);
  timestrip_add(#u5);
  timestrip_add(#u6);
  timestrip_add(#u7);
  timestrip_add(#u8);
  timestrip_add(#u9);
  timestrip_add(#u10);
  timestrip_add(#u11);
  timestrip_add(#u12);
  timestrip_add(#u13);
  timestrip_add(#u14);
  timestrip_add(#u15);
  timestrip_setup(#ffdf68, #ff7048, 9500ms);
}
function update(dt: time) {
  timestrip_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-time-strip.dom](../../TESTS/scenes/typo-time-strip.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/time-strip`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.
