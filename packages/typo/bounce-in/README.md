# typo/bounce-in 0.1.0

Chữ rơi từ trên xuống và nảy nhẹ khi chạm, từng chữ một.

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `bouncein_add(e)` theo thứ tự đọc (tối đa 24), `bouncein_setup(stagger, ms, holdms, d)` một lần ở `init()`, `bouncein_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="81,22,6,8"><text id="w0" style="color: #ffd040">K</text></div>
<div id="c1" rect="89,22,6,8"><text id="w1" style="color: #ffd040">H</text></div>
<div id="c2" rect="97,22,6,8"><text id="w2" style="color: #ffd040">A</text></div>
<div id="c3" rect="105,22,6,8"><text id="w3" style="color: #ffd040">I</text></div>
</scene>
<script>
import { bouncein_add, bouncein_setup, bouncein_step } from "typo/bounce-in";
function init() {
  bouncein_add(#w0);
  bouncein_add(#w1);
  bouncein_add(#w2);
  bouncein_add(#w3);
  bouncein_setup(110ms, 600ms, 3s, 14);
}
function update(dt: time) { bouncein_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `stagger` | 100 | 0..1000 ms | trễ giữa hai chữ |
| `ms` | 500 | 50..5000 ms | thời gian rơi một chữ |
| `holdms` | 3000 | 0..60000 ms | thời gian giữ |
| `d` | 12 | 2..40 px | độ cao rơi |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
