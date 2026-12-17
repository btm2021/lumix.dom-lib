# typo/glitch 0.1.0

Nhiễu nhẹ: thỉnh thoảng một chữ giật lệch 1–3 px và đổi màu xanh/tím trong chốc lát rồi về lại (không nháy gắt).
Dùng `rand` có hạt (đặt `seed` ở `<script>`): cùng hạt thì cùng dãy nhiễu.

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `glitch_add(e)` theo thứ tự đọc (tối đa 24), `glitch_setup(base, gapms, a)` một lần ở `init()`, `glitch_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #d8e8ff">L</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #d8e8ff">U</text></div>
<div id="c2" rect="93,22,6,8"><text id="w2" style="color: #d8e8ff">M</text></div>
<div id="c3" rect="101,22,6,8"><text id="w3" style="color: #d8e8ff">I</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #d8e8ff">X</text></div>
</scene>
<script>
import { glitch_add, glitch_setup, glitch_step } from "typo/glitch";
function init() {
  glitch_add(#w0);
  glitch_add(#w1);
  glitch_add(#w2);
  glitch_add(#w3);
  glitch_add(#w4);
  glitch_setup(#d8e8ff, 1200ms, 2);
}
function update(dt: time) { glitch_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `base` | — | màu | màu chữ thường (khôi phục sau mỗi lần nhiễu) |
| `gapms` | 2500 ms | 500..20000 | khoảng cách trung bình giữa hai lần nhiễu |
| `a` | 2 px | 1..4 | độ giật |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
