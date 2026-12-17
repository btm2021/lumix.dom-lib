# typo/fade-in 0.1.0

Chữ hiện dần từng chữ (mờ → rõ), giữ, mờ đi rồi lặp.

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `fadein_add(e)` theo thứ tự đọc (tối đa 24), `fadein_setup(stagger, ms, holdms)` một lần ở `init()`, `fadein_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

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
import { fadein_add, fadein_setup, fadein_step } from "typo/fade-in";
function init() {
  fadein_add(#w0);
  fadein_add(#w1);
  fadein_add(#w2);
  fadein_add(#w3);
  fadein_add(#w4);
  fadein_setup(120ms, 500ms, 3s);
}
function update(dt: time) { fadein_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `stagger` | 100 | 0..1000 ms | trễ giữa hai chữ |
| `ms` | 500 | 50..5000 ms | thời gian hiện một chữ |
| `holdms` | 3000 | 0..60000 ms | thời gian giữ chữ rõ |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
