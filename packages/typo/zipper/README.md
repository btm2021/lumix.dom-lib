# typo/zipper 0.1.0

Chữ xen kẽ trượt vào: chữ lẻ từ trên, chữ chẵn từ dưới, như khoá kéo.

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `zipper_add(e)` theo thứ tự đọc (tối đa 24), `zipper_setup(stagger, ms, holdms, px)` một lần ở `init()`, `zipper_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #ffd040">M</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #ffd040">O</text></div>
<div id="c3" rect="101,22,6,8"><text id="w3" style="color: #ffd040">C</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #ffd040">U</text></div>
</scene>
<script>
import { zipper_add, zipper_setup, zipper_step } from "typo/zipper";
function init() {
  zipper_add(#w0);
  zipper_add(#w1);
  zipper_add(#w3);
  zipper_add(#w4);
  zipper_setup(70ms, 500ms, 3s, 16);
}
function update(dt: time) { zipper_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `stagger` | 80 | 0..1000 ms | trễ giữa hai chữ |
| `ms` | 500 | 50..5000 ms | thời gian trượt một chữ |
| `holdms` | 3000 | 0..60000 ms | thời gian giữ |
| `px` | 16 | 2..40 px | quãng trượt |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
