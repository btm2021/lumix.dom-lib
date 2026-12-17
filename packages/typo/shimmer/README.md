# typo/shimmer 0.1.0

Vệt sáng quét qua chữ: chữ màu nền, một dải sáng trượt từ trái sang phải rồi nghỉ, lặp lại.

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `shimmer_add(e)` theo thứ tự đọc (tối đa 24), `shimmer_setup(base, hi, period, width)` một lần ở `init()`, `shimmer_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #e0a020">G</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #e0a020">I</text></div>
<div id="c2" rect="93,22,6,8"><text id="w2" style="color: #e0a020">A</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #e0a020">V</text></div>
</scene>
<script>
import { shimmer_add, shimmer_setup, shimmer_step } from "typo/shimmer";
function init() {
  shimmer_add(#w0);
  shimmer_add(#w1);
  shimmer_add(#w2);
  shimmer_add(#w4);
  shimmer_setup(#e0a020, #ffffff, 1600ms, 3);
}
function update(dt: time) { shimmer_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `base` | — | màu | màu chữ lúc nghỉ |
| `hi` | — | màu | màu ở giữa vệt sáng |
| `period` | 1400 ms | 300..10000 | một lượt quét (nghỉ thêm nửa chừng đó) |
| `width` | 3 | 1..8 chữ | nửa bề rộng vệt sáng |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
