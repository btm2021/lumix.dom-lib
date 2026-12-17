# typo/s4d-annotation-lift 0.1.0

Dấu chú thích đọc từ hai đầu, chữ gần giữa được nâng lên sau cùng, tạo một dạng vào chữ hình sóng hai phía.

## API

- `s4d_annotation_lift_add(e: el)`
- `s4d_annotation_lift_setup(period: time, strength: int)`
- `s4d_annotation_lift_step(dt: time)`

- Chu kỳ (ms): mặc định 8400; 2600…14000.
- Biên độ (px): mặc định 7; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_annotation_lift_add, s4d_annotation_lift_setup, s4d_annotation_lift_step } from "typo/s4d-annotation-lift";
function init() {
  s4d_annotation_lift_add(#l0);
  s4d_annotation_lift_add(#l1);
  s4d_annotation_lift_add(#l2);
  s4d_annotation_lift_add(#l3);
  s4d_annotation_lift_add(#l4);
  s4d_annotation_lift_add(#l5);
  s4d_annotation_lift_add(#l6);
  s4d_annotation_lift_setup(8400ms, 7);
}
function update(dt: time) { s4d_annotation_lift_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-annotation-lift.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
