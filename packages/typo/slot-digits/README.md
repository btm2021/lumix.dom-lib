# typo/slot-digits 0.1.0

Số quay rồi chốt: các chữ số nhảy ngẫu nhiên, chốt dần từ trái sang phải về đúng giá trị, giữ, rồi quay lại.

Dùng: một phần tử `<text>` có chữ ban đầu đủ số chữ số của giá trị; `slot_setup(#so, giatri, ms, holdms)` một lần ở `init()`, `slot_step(dt)` ở `update()`.

## Ví dụ

```
<scene size="192x64">
<div id="a" rect="0,22,192,8"><text id="so" style="text-align: center">00000</text></div>
</scene>
<script>
import { slot_setup, slot_step } from "typo/slot-digits";
function init() { slot_setup(#so, 24680, 1400ms, 2500ms); }
function update(dt: time) { slot_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `te` | — | phần tử chữ | nơi hiện số (chữ đầu của phần tử có đủ số chữ số) |
| `value` | — | 0..999999999 | giá trị cuối cùng |
| `ms` | 1200 ms | 300..10000 | thời gian quay |
| `holdms` | 2500 ms | 0..60000 | thời gian giữ số đúng |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.
