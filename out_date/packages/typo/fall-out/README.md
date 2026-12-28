# typo/fall-out 0.1.0

Chữ giữ yên rồi rơi từng chữ một (mờ dần), cuối cùng hiện lại cả dòng, lặp.

Dùng: mỗi chữ cái là một phần tử `<text>` riêng trong cảnh; gọi `fallout_add(e)` theo thứ tự đọc (tối đa 24), `fallout_setup(holdms, stagger, d)` một lần ở `init()`, `fallout_step(dt)` ở `update()`. Một phần tử chữ dữ liệu sống cũng thêm được như "một chữ" (chỉ nên dùng hiệu ứng đổi màu/độ mờ).

## Ví dụ

```
<scene size="192x64">
<div id="c0" rect="77,22,6,8"><text id="w0" style="color: #ff7050">H</text></div>
<div id="c1" rect="85,22,6,8"><text id="w1" style="color: #ff7050">E</text></div>
<div id="c2" rect="93,22,6,8"><text id="w2" style="color: #ff7050">T</text></div>
<div id="c4" rect="109,22,6,8"><text id="w4" style="color: #ff7050">H</text></div>
</scene>
<script>
import { fallout_add, fallout_setup, fallout_step } from "typo/fall-out";
function init() {
  fallout_add(#w0);
  fallout_add(#w1);
  fallout_add(#w2);
  fallout_add(#w4);
  fallout_setup(1500ms, 90ms, 20);
}
function update(dt: time) { fallout_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `holdms` | 2500 ms | 0..60000 | thời gian giữ yên |
| `stagger` | 90 ms | 0..1000 | trễ giữa hai chữ |
| `d` | 20 px | 4..40 | quãng rơi |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
