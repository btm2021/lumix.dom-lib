# typo/sway 0.1.0

Chữ lắc ngang theo sóng: mỗi chữ lệch sang trái phải, lệch pha tạo làn sóng ngang (nhẹ).

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `sway_add(e)` theo thứ tự đọc (tối đa 24), `sway_setup(a, period, lagv)` một lần ở `init()`, `sway_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #a0ff80">L</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #a0ff80">A</text></div>
<div id="c2" rect="93,22,6,8"><text id="w2" style="color: #a0ff80">C</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #a0ff80">L</text></div>
</scene>
<script>
import { sway_add, sway_setup, sway_step } from "typo/sway";
function init() {
  sway_add(#w0);
  sway_add(#w1);
  sway_add(#w2);
  sway_add(#w4);
  sway_setup(3, 1800ms, 45);
}
function update(dt: time) { sway_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `a` | 2 px | 1..6 | biên độ lắc |
| `period` | 1800 ms | 400..10000 | một nhịp lắc |
| `lagv` | 45 | 0..180 độ | lệch pha giữa hai chữ |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
