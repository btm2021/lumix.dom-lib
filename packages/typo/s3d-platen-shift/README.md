# typo/s3d-platen-shift 0.1.0

Dòng chữ chia cụm ba ký tự: hai phía trượt như tab mở bản in, ký tự giữa làm mốc. Thể hiện tốt trên font pixel.

## API

- `s3d_platen_shift_add(e: el)`
- `s3d_platen_shift_setup(period: time, strength: int)`
- `s3d_platen_shift_step(dt: time)`

- Chu kỳ (ms): mặc định 7100; 2600…14000.
- Biên độ (px): mặc định 6; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s3d_platen_shift_add, s3d_platen_shift_setup, s3d_platen_shift_step } from "typo/s3d-platen-shift";
function init() {
  s3d_platen_shift_add(#l0);
  s3d_platen_shift_add(#l1);
  s3d_platen_shift_add(#l2);
  s3d_platen_shift_add(#l3);
  s3d_platen_shift_add(#l4);
  s3d_platen_shift_add(#l5);
  s3d_platen_shift_setup(7100ms, 6);
}
function update(dt: time) { s3d_platen_shift_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s3d-platen-shift.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
