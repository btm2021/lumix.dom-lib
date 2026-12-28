# typo/underline 0.1.0

Gạch chân chạy: thanh kẻ dưới chữ gồm các đoạn nhỏ, vẽ dần từ trái sang phải, giữ, rồi tan dần cũng từ trái sang phải, lặp.

Dùng: đặt một hàng `<div>` mỏng (có `background`) sát nhau dưới chữ làm các đoạn của vạch; `underline_add(e)` từng đoạn từ trái sang phải (tối đa 24), `underline_setup(ms, holdms)` một lần ở `init()`, `underline_step(dt)` ở `update()`.

## Ví dụ

```
<scene size="192x64">
<div id="a" rect="0,20,192,8"><text id="t1" style="text-align: center">LUMIX</text></div>
<div id="s0" rect="76,31,4,2" style="background: #ffd040"></div>
<div id="s1" rect="80,31,4,2" style="background: #ffd040"></div>
<div id="s2" rect="84,31,4,2" style="background: #ffd040"></div>
<div id="s3" rect="88,31,4,2" style="background: #ffd040"></div>
<div id="s4" rect="92,31,4,2" style="background: #ffd040"></div>
<div id="s5" rect="96,31,4,2" style="background: #ffd040"></div>
<div id="s6" rect="100,31,4,2" style="background: #ffd040"></div>
<div id="s7" rect="104,31,4,2" style="background: #ffd040"></div>
<div id="s8" rect="108,31,4,2" style="background: #ffd040"></div>
<div id="s9" rect="112,31,4,2" style="background: #ffd040"></div>
</scene>
<script>
import { underline_add, underline_setup, underline_step } from "typo/underline";
function init() {
  underline_add(#s0);
  underline_add(#s1);
  underline_add(#s2);
  underline_add(#s3);
  underline_add(#s4);
  underline_add(#s5);
  underline_add(#s6);
  underline_add(#s7);
  underline_add(#s8);
  underline_add(#s9);
  underline_setup(700ms, 2s);
}
function update(dt: time) { underline_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `ms` | 600 ms | 100..5000 | thời gian vẽ, và thời gian tan đi |
| `holdms` | 2000 ms | 0..60000 | thời gian giữ đủ vạch |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
