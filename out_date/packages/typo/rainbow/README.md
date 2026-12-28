# typo/rainbow 0.1.0

Cầu vồng chạy qua chữ: mỗi chữ một màu, màu trôi dần (tươi vừa, không chói). Dùng được cho chữ dữ liệu sống (1 phần tử, chỉ đổi màu).

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `rainbow_add(e)` theo thứ tự đọc (tối đa 24), `rainbow_setup(period, spreadv)` một lần ở `init()`, `rainbow_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #ffffff">C</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #ffffff">A</text></div>
<div id="c2" rect="93,22,6,8"><text id="w2" style="color: #ffffff">U</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #ffffff">V</text></div>
</scene>
<script>
import { rainbow_add, rainbow_setup, rainbow_step } from "typo/rainbow";
function init() {
  rainbow_add(#w0);
  rainbow_add(#w1);
  rainbow_add(#w2);
  rainbow_add(#w4);
  rainbow_setup(4s, 130);
}
function update(dt: time) { rainbow_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 4000 ms | 500..20000 | một vòng màu |
| `spreadv` | 120 | 0..400 | lệch màu giữa hai chữ (0 = cả dòng một màu) |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
