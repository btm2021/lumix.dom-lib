# typo/twinkle 0.1.0

Chữ lấp lánh: mỗi chữ sáng tối theo nhịp riêng, trông như ngẫu nhiên nhưng cố định (không dùng rand).

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `twinkle_add(e)` theo thứ tự đọc (tối đa 24), `twinkle_setup(lov, period)` một lần ở `init()`, `twinkle_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #fff0a0">L</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #fff0a0">A</text></div>
<div id="c2" rect="93,22,6,8"><text id="w2" style="color: #fff0a0">P</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #fff0a0">L</text></div>
</scene>
<script>
import { twinkle_add, twinkle_setup, twinkle_step } from "typo/twinkle";
function init() {
  twinkle_add(#w0);
  twinkle_add(#w1);
  twinkle_add(#w2);
  twinkle_add(#w4);
  twinkle_setup(100, 1500ms);
}
function update(dt: time) { twinkle_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `lov` | 110 | 0..230 | độ mờ thấp nhất (alpha) |
| `period` | 1600 ms | 400..10000 | chu kỳ của chữ chậm nhất |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
