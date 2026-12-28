# typo/s3d-raster-align 0.1.0

Mốc quét đo từng chữ rồi đưa nó về đúng đường cơ sở. Chữ đang lấy mẫu đổi tông dịu; không biến chữ thành ảnh.

## API

- `s3d_raster_align_add(e: el)`
- `s3d_raster_align_setup(period: time, strength: int)`
- `s3d_raster_align_step(dt: time)`

- Chu kỳ (ms): mặc định 6400; 2600…14000.
- Biên độ (px): mặc định 6; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s3d_raster_align_add, s3d_raster_align_setup, s3d_raster_align_step } from "typo/s3d-raster-align";
function init() {
  s3d_raster_align_add(#l0);
  s3d_raster_align_add(#l1);
  s3d_raster_align_add(#l2);
  s3d_raster_align_add(#l3);
  s3d_raster_align_add(#l4);
  s3d_raster_align_add(#l5);
  s3d_raster_align_setup(6400ms, 6);
}
function update(dt: time) { s3d_raster_align_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s3d-raster-align.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
