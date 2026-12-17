# typo/s4d-admission-stencil 0.1.0

Chữ nơi cửa vào sáng tăng từ hai đầu vào giữa, phần chưa hiện vẫn hơi đọc được để không làm mất thông tin.

## API

- `s4d_admission_stencil_add(e: el)`
- `s4d_admission_stencil_setup(period: time, strength: int)`
- `s4d_admission_stencil_step(dt: time)`

- Chu kỳ (ms): mặc định 7300; 2600…14000.
- Biên độ (px): mặc định 5; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_admission_stencil_add, s4d_admission_stencil_setup, s4d_admission_stencil_step } from "typo/s4d-admission-stencil";
function init() {
  s4d_admission_stencil_add(#l0);
  s4d_admission_stencil_add(#l1);
  s4d_admission_stencil_add(#l2);
  s4d_admission_stencil_add(#l3);
  s4d_admission_stencil_add(#l4);
  s4d_admission_stencil_add(#l5);
  s4d_admission_stencil_setup(7300ms, 5);
}
function update(dt: time) { s4d_admission_stencil_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-admission-stencil.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
