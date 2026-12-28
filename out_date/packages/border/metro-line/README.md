# border/metro-line 0.1.0

Hai đoàn tàu ba toa chạy trên một tuyến khép kín. Tàu hãm tốc trước ga, dừng một nhịp rồi cùng rời ga; chấm trong toa là cửa sổ.

Chọn chu kỳ dài để khách kịp nhìn khoảng dừng. Dùng quanh tiêu đề chỉ đường, không dùng làm chỉ báo tàu thật.

## API

- `setup(w: int, h: int, theme: int, period: int, reverse: int)` trong `init()`: nhận kích thước canvas và đặt pha về đầu.
- `step(dt: time)` trong `update(dt)`: cộng tối đa 100 ms cho mỗi khung; không đọc đồng hồ ngoài.
- `paint()` trong `draw()`: vẽ viền lên canvas đen đục. Đặt canvas **trước** chữ hoặc hình cần bao quanh, không đặt đè lên nội dung.

| Tham số | Giá trị | Mặc định |
| --- | --- | --- |
| `theme` | 0 biển, 1 hổ phách, 2 ngọc, 3 phong lan | 0 |
| `period` | 3.200–18.000 ms cho một chu kỳ của hoạt cảnh | 12800 ms |
| `reverse` | 0 xuôi, 1 phát ngược chuyển động | 0 |

## Ví dụ

```html
<scene size="192x64">
<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv" seed="7">
import { setup, step, paint } from "border/metro-line";
function init() { setup(cv.w, cv.h, 0, 12800, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

## Card

Cảnh thử: `packages/TESTS/scenes/border-metro-line.dom` (192 × 64). Dùng vùng tối thiểu 64 × 32 để các chi tiết không chồng lên nhau quá nhiều. Viền chiếm tối đa 6 px mỗi cạnh; chừa 8 px cho phần chữ bên trong. Bảng màu hằng, không dùng ảnh, phông chữ hay mã native.
