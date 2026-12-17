# typo/s3d-phase-inverter 0.1.0

Hiệu ứng lệch pha hai trục: mỗi chữ qua nửa vòng được đảo chiều dọc, còn biên độ ngang nhỏ.

## API

- `s3d_phase_inverter_add(e: el)`
- `s3d_phase_inverter_setup(period: time, strength: int)`
- `s3d_phase_inverter_step(dt: time)`

- Chu kỳ (ms): mặc định 6600; 2600…14000.
- Biên độ (px): mặc định 7; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s3d_phase_inverter_add, s3d_phase_inverter_setup, s3d_phase_inverter_step } from "typo/s3d-phase-inverter";
function init() {
  s3d_phase_inverter_add(#l0);
  s3d_phase_inverter_add(#l1);
  s3d_phase_inverter_add(#l2);
  s3d_phase_inverter_add(#l3);
  s3d_phase_inverter_add(#l4);
  s3d_phase_inverter_setup(6600ms, 7);
}
function update(dt: time) { s3d_phase_inverter_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s3d-phase-inverter.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
