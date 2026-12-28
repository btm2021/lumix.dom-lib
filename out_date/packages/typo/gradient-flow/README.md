# typo/gradient-flow 0.1.0

Dải màu trôi qua chữ: hai màu pha qua lại dọc dòng, trôi chậm. Dùng được cho chữ dữ liệu sống (chỉ đổi màu).

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `gflow_add(e)` theo thứ tự đọc (tối đa 24), `gflow_setup(c1, c2, period, spreadv)` một lần ở `init()`, `gflow_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #ffd040">L</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #ffd040">U</text></div>
<div id="c2" rect="93,22,6,8"><text id="w2" style="color: #ffd040">M</text></div>
<div id="c3" rect="101,22,6,8"><text id="w3" style="color: #ffd040">I</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #ffd040">X</text></div>
</scene>
<script>
import { gflow_add, gflow_setup, gflow_step } from "typo/gradient-flow";
function init() {
  gflow_add(#w0);
  gflow_add(#w1);
  gflow_add(#w2);
  gflow_add(#w3);
  gflow_add(#w4);
  gflow_setup(#ffd040, #ff4080, 4s, 48);
}
function update(dt: time) { gflow_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `c1, c2` | — | màu | hai màu của dải |
| `period` | 4000 ms | 500..20000 | một chu kỳ trôi |
| `spreadv` | 48 | 0..128 | lệch pha giữa hai chữ (một vòng = 512) |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
