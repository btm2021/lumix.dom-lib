# typo/slide-in 0.1.0

Chữ trượt vào từ 1 trong 4 hướng (trái, phải, trên, dưới), vừa trượt vừa rõ dần.

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `slidein_add(e)` theo thứ tự đọc (tối đa 24), `slidein_setup(stagger, ms, holdms, d, px)` một lần ở `init()`, `slidein_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #ffd040">X</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #ffd040">I</text></div>
<div id="c2" rect="93,22,6,8"><text id="w2" style="color: #ffd040">N</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #ffd040">C</text></div>
</scene>
<script>
import { slidein_add, slidein_setup, slidein_step } from "typo/slide-in";
function init() {
  slidein_add(#w0);
  slidein_add(#w1);
  slidein_add(#w2);
  slidein_add(#w4);
  slidein_setup(90ms, 500ms, 3s, 0, 24);
}
function update(dt: time) { slidein_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `stagger` | 100 | 0..1000 ms | trễ giữa hai chữ |
| `ms` | 500 | 50..5000 ms | thời gian trượt một chữ |
| `holdms` | 3000 | 0..60000 ms | thời gian giữ |
| `d` | 0 | 0..3 | hướng vào: 0 trái, 1 phải, 2 trên, 3 dưới |
| `px` | 24 | 2..64 px | quãng trượt |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
