# typo/spread 0.1.0

Cả dòng chữ nở ra từ giữa (chữ dồn vào tâm rồi giãn đến vị trí), mờ → rõ.

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `spread_add(e)` theo thứ tự đọc (tối đa 24), `spread_setup(stagger, ms, holdms)` một lần ở `init()`, `spread_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="81,22,6,8"><text id="w0" style="color: #ffd040">G</text></div>
<div id="c1" rect="89,22,6,8"><text id="w1" style="color: #ffd040">I</text></div>
<div id="c2" rect="97,22,6,8"><text id="w2" style="color: #ffd040">A</text></div>
<div id="c3" rect="105,22,6,8"><text id="w3" style="color: #ffd040">M</text></div>
</scene>
<script>
import { spread_add, spread_setup, spread_step } from "typo/spread";
function init() {
  spread_add(#w0);
  spread_add(#w1);
  spread_add(#w2);
  spread_add(#w3);
  spread_setup(0ms, 900ms, 3s);
}
function update(dt: time) { spread_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `stagger` | (bỏ qua) | — | giữ cho cùng mẫu gọi, luôn 0 |
| `ms` | 800 | 50..5000 ms | thời gian nở |
| `holdms` | 3000 | 0..60000 ms | thời gian giữ |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
