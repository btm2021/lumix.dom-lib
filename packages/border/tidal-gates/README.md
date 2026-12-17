# border/tidal-gates 0.1.0

Sáu cặp cửa trượt mở dần rồi khép lại theo sóng. Dải sáng ở giữa lộ rộng hay hẹp theo khoảng cách giữa hai cánh; các chốt không đổi vị trí.

Phù hợp biển hồ bơi hoặc khu giải trí. Màu sáng qua khe là điểm nhấn; không nên đặt nội dung lên vùng có cửa trượt.

## API

- `setup(w: int, h: int, theme: int, period: int, reverse: int)` trong `init()`: nhận kích thước canvas và đặt pha về đầu.
- `step(dt: time)` trong `update(dt)`: cộng tối đa 100 ms cho mỗi khung; không đọc đồng hồ ngoài.
- `paint()` trong `draw()`: vẽ viền lên canvas đen đục. Đặt canvas **trước** chữ hoặc hình cần bao quanh, không đặt đè lên nội dung.

| Tham số | Giá trị | Mặc định |
| --- | --- | --- |
| `theme` | 0 biển, 1 hổ phách, 2 ngọc, 3 phong lan | 0 |
| `period` | 3.200–18.000 ms cho một chu kỳ của hoạt cảnh | 7600 ms |
| `reverse` | 0 xuôi, 1 phát ngược chuyển động | 0 |

## Ví dụ

```html
<scene size="192x64">
<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv" seed="7">
import { setup, step, paint } from "border/tidal-gates";
function init() { setup(cv.w, cv.h, 0, 7600, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Cảnh thử: `packages/TESTS/scenes/border-tidal-gates.dom` (192 × 64). Dùng vùng tối thiểu 64 × 32 để các chi tiết không chồng lên nhau quá nhiều. Viền chiếm tối đa 6 px mỗi cạnh; chừa 8 px cho phần chữ bên trong. Bảng màu hằng, không dùng ảnh, phông chữ hay mã native.
