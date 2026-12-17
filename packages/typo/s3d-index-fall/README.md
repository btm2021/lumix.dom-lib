# typo/s3d-index-fall 0.1.0

Mỗi ký tự rơi đúng một khoảng nhỏ theo thứ tự chỉ số, giữ hàng phẳng một nhịp rồi nhấc cả dòng chuẩn bị chu kỳ tiếp.

## API

- `s3d_index_fall_add(e: el)`
- `s3d_index_fall_setup(period: time, strength: int)`
- `s3d_index_fall_step(dt: time)`

- Chu kỳ (ms): mặc định 5800; 2600…14000.
- Biên độ (px): mặc định 8; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s3d_index_fall_add, s3d_index_fall_setup, s3d_index_fall_step } from "typo/s3d-index-fall";
function init() {
  s3d_index_fall_add(#l0);
  s3d_index_fall_add(#l1);
  s3d_index_fall_add(#l2);
  s3d_index_fall_add(#l3);
  s3d_index_fall_add(#l4);
  s3d_index_fall_setup(5800ms, 8);
}
function update(dt: time) { s3d_index_fall_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s3d-index-fall.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
