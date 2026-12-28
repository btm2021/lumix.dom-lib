# typo/s3d-elevation-stepper 0.1.0

Dòng chữ tách thành các bậc cao thấp theo cụm. Hình bậc chuyển đều, không kéo nhòe nét chữ.

## API

- `s3d_elevation_stepper_add(e: el)`
- `s3d_elevation_stepper_setup(period: time, strength: int)`
- `s3d_elevation_stepper_step(dt: time)`

- Chu kỳ (ms): mặc định 6800; 2600…14000.
- Biên độ (px): mặc định 6; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s3d_elevation_stepper_add, s3d_elevation_stepper_setup, s3d_elevation_stepper_step } from "typo/s3d-elevation-stepper";
function init() {
  s3d_elevation_stepper_add(#l0);
  s3d_elevation_stepper_add(#l1);
  s3d_elevation_stepper_add(#l2);
  s3d_elevation_stepper_add(#l3);
  s3d_elevation_stepper_add(#l4);
  s3d_elevation_stepper_add(#l5);
  s3d_elevation_stepper_setup(6800ms, 6);
}
function update(dt: time) { s3d_elevation_stepper_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s3d-elevation-stepper.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
