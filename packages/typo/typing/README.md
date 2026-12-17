# typo/typing 0.1.0

Chữ gõ từng chữ như đánh máy: hiện lần lượt, giữ, xoá sạch rồi gõ lại. `typing_count()` cho biết đã hiện mấy chữ (để đặt con trỏ `typo/caret`).

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `typing_add(e)` theo thứ tự đọc (tối đa 24), `typing_setup(stagger, holdms)` một lần ở `init()`, `typing_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #80ffb0">G</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #80ffb0">O</text></div>
<div id="c3" rect="101,22,6,8"><text id="w3" style="color: #80ffb0">C</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #80ffb0">H</text></div>
</scene>
<script>
import { typing_add, typing_setup, typing_step } from "typo/typing";
function init() {
  typing_add(#w0);
  typing_add(#w1);
  typing_add(#w3);
  typing_add(#w4);
  typing_setup(110ms, 3s);
}
function update(dt: time) { typing_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `stagger` | 90 | 20..1000 ms | thời gian giữa hai chữ |
| `holdms` | 3000 | 0..60000 ms | thời gian giữ đủ chữ |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
