# typo/breathe 0.1.0

Chữ thở sáng: độ sáng lên xuống nhịp nhàng (sin), có thể lệch pha giữa các chữ thành làn sóng sáng. Dùng được cho chữ dữ liệu sống (1 phần tử, chỉ đổi độ mờ).

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `breathe_add(e)` theo thứ tự đọc (tối đa 24), `breathe_setup(lov, period, lagv)` một lần ở `init()`, `breathe_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #7fd8ff">L</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #7fd8ff">U</text></div>
<div id="c2" rect="93,22,6,8"><text id="w2" style="color: #7fd8ff">M</text></div>
<div id="c3" rect="101,22,6,8"><text id="w3" style="color: #7fd8ff">I</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #7fd8ff">X</text></div>
</scene>
<script>
import { breathe_add, breathe_setup, breathe_step } from "typo/breathe";
function init() {
  breathe_add(#w0);
  breathe_add(#w1);
  breathe_add(#w2);
  breathe_add(#w3);
  breathe_add(#w4);
  breathe_setup(70, 2400ms, 18);
}
function update(dt: time) { breathe_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `lov` | 90 | 0..250 | độ mờ thấp nhất (alpha) |
| `period` | 2000 ms | 400..20000 | một nhịp thở |
| `lagv` | 0 | 0..90 độ | lệch pha giữa hai chữ (0 = cả dòng cùng thở) |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
