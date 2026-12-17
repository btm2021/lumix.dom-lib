# typo/s3d-timing-offset 0.1.0

Hai nhóm ký tự chẵn–lẻ đổi lệch ngang ở hai pha, giống đường timing hai kênh. Luôn giữ cao độ chữ.

## API

- `s3d_timing_offset_add(e: el)`
- `s3d_timing_offset_setup(period: time, strength: int)`
- `s3d_timing_offset_step(dt: time)`

- Chu kỳ (ms): mặc định 5600; 2600…14000.
- Biên độ (px): mặc định 6; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s3d_timing_offset_add, s3d_timing_offset_setup, s3d_timing_offset_step } from "typo/s3d-timing-offset";
function init() {
  s3d_timing_offset_add(#l0);
  s3d_timing_offset_add(#l1);
  s3d_timing_offset_add(#l2);
  s3d_timing_offset_add(#l3);
  s3d_timing_offset_add(#l4);
  s3d_timing_offset_add(#l5);
  s3d_timing_offset_setup(5600ms, 6);
}
function update(dt: time) { s3d_timing_offset_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s3d-timing-offset.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
