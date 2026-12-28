# border/courier-route 0.1.0

Bốn xe nhận kiện hàng tại kho, giao ở trạm đích rồi trở về bằng đường trong. Kiện hàng đổi vị trí giữa xe và trạm trong lúc xe dừng.

Hợp biển chuyển phát. Kho là vạch lớn ở mép ngoài, đường quay về là nét mảnh phía trong.

## API

- `setup(w: int, h: int, theme: int, period: int, reverse: int)` trong `init()`: nhận kích thước canvas và đặt pha về đầu.
- `step(dt: time)` trong `update(dt)`: cộng tối đa 100 ms cho mỗi khung; không đọc đồng hồ ngoài.
- `paint()` trong `draw()`: vẽ viền lên canvas đen đục. Đặt canvas **trước** chữ hoặc hình cần bao quanh, không đặt đè lên nội dung.

| Tham số | Giá trị | Mặc định |
| --- | --- | --- |
| `theme` | 0 biển, 1 hổ phách, 2 ngọc, 3 phong lan | 1 |
| `period` | 3.200–18.000 ms cho một chu kỳ của hoạt cảnh | 8400 ms |
| `reverse` | 0 xuôi, 1 phát ngược chuyển động | 0 |

## Ví dụ

```html
<scene size="192x64">
<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv" seed="7">
import { setup, step, paint } from "border/courier-route";
function init() { setup(cv.w, cv.h, 1, 8400, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Cảnh thử: `packages/TESTS/scenes/border-courier-route.dom` (192 × 64). Dùng vùng tối thiểu 64 × 32 để các chi tiết không chồng lên nhau quá nhiều. Viền chiếm tối đa 6 px mỗi cạnh; chừa 8 px cho phần chữ bên trong. Bảng màu hằng, không dùng ảnh, phông chữ hay mã native.
