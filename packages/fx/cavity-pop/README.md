# fx/cavity-pop 0.1.0

Khuôn lỗ tròn đặt trên than hồng: mỗi lỗ nở một đĩa bánh từ chấm nhỏ ra đầy lỗ trong 350 ms (ease-out), nảy phồng 2 px, mép đổi cam rồi dịu, giữa đĩa có lòng đỏ. Các lỗ bắt đầu lần lượt cách nhau `gapms`, quét lần lượt từng cột từ trái sang phải. Cuối chu kỳ 260 ms cuối các đĩa xẹp để vòng sau nổ lại. Canvas đục, nền khuôn luôn tối: đặt dưới chữ.

## API

- `enum Tint`
- `setup(w, h, cols, rows, period, gapms, tintv, offset)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `cols` 1..12 (6), `rows` 1..4 (2), `cols*rows` tối đa 24, `period` 2000..14000 ms (5000), `gapms` 40..300 (120), `tint` dough|pandan|taro, `offset` 0..13999: đặt đồng hồ riêng của gói để chu kỳ bắt đầu đúng lúc một màn bắt đầu (offset = bội của period trừ thời điểm bắt đầu màn).

## Ví dụ

```
<div rect="0,20,96,44"><canvas id="cv"></canvas></div>
<script for="cv">
import { setup, step, paint } from "fx/cavity-pop";
function init() { setup(cv.w, cv.h, 6, 2, 5000, 120, 0, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Chạy trên card (script VM .dpv): màu là hằng, chỉ một bản gói mỗi `<script for>`. Màu không đổi theo bảng màu của mẫu (canvas): chọn bằng enum.
