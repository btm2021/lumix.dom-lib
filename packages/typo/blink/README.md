# typo/blink 0.1.0

Chữ nháy nhẹ: sáng một lúc, mờ xuống êm, tối một lúc, sáng lại (không nháy gắt). Dùng được cho chữ dữ liệu sống.

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `blink_add(e)` theo thứ tự đọc (tối đa 24), `blink_setup(onms, offms, lov)` một lần ở `init()`, `blink_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #ff9060">M</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #ff9060">O</text></div>
<div id="c3" rect="101,22,6,8"><text id="w3" style="color: #ff9060">C</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #ff9060">U</text></div>
</scene>
<script>
import { blink_add, blink_setup, blink_step } from "typo/blink";
function init() {
  blink_add(#w0);
  blink_add(#w1);
  blink_add(#w3);
  blink_add(#w4);
  blink_setup(1200ms, 400ms, 40);
}
function update(dt: time) { blink_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `onms` | 1500 ms | 200..20000 | thời gian sáng |
| `offms` | 500 ms | 100..20000 | thời gian mờ |
| `lov` | 40 | 0..200 | độ mờ khi tối (alpha) |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
