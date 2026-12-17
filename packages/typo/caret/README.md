# typo/caret 0.1.0

Con trỏ nhấp nháy: một vạch (div) sáng tối êm như con trỏ nhập liệu; `caret_move(x)` dời nó (ví dụ theo `typing_count()` của `typo/typing`).

Dùng: `caret_setup(#cr, onms, offms)` một lần ở `init()`, `caret_step(dt)` ở `update()`; `caret_move(x)` khi cần dời.

## Ví dụ

```
<scene size="192x64">
<div id="a" rect="0,22,192,8"><text id="t1" style="text-align: center">NHAP TEN</text></div>
<div id="cr" rect="124,21,4,10" style="background: #ffffff"></div>
</scene>
<script>
import { caret_setup, caret_step } from "typo/caret";
function init() { caret_setup(#cr, 530ms, 400ms); }
function update(dt: time) { caret_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `e` | — | phần tử | con trỏ (div mỏng có nền, hoặc chữ `_`) |
| `onms` | 530 ms | 100..5000 | thời gian sáng |
| `offms` | 400 ms | 100..5000 | thời gian tối |
| `x (caret_move)` | — | px | dời con trỏ tới x |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
