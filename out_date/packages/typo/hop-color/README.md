# typo/hop-color 0.1.0

Từng chữ lần lượt đổi màu: một chữ sáng màu nhấn chạy dọc dòng, chữ vừa qua nhạt dần.

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `hopcolor_add(e)` theo thứ tự đọc (tối đa 24), `hopcolor_setup(base, hi, stepv)` một lần ở `init()`, `hopcolor_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #ffffff">X</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #ffffff">I</text></div>
<div id="c2" rect="93,22,6,8"><text id="w2" style="color: #ffffff">N</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #ffffff">C</text></div>
</scene>
<script>
import { hopcolor_add, hopcolor_setup, hopcolor_step } from "typo/hop-color";
function init() {
  hopcolor_add(#w0);
  hopcolor_add(#w1);
  hopcolor_add(#w2);
  hopcolor_add(#w4);
  hopcolor_setup(#ffffff, #ff5090, 160ms);
}
function update(dt: time) { hopcolor_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `base` | — | màu | màu chữ thường |
| `hi` | — | màu | màu nhấn |
| `stepv` | 150 ms | 40..2000 | thời gian mỗi chữ |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
