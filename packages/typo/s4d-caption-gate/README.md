# typo/s4d-caption-gate 0.1.0

Các chữ phụ đề trượt ngang về tâm theo hai phía, sau đó nghỉ để đọc thay vì kéo chữ liên tục.

## API

- `s4d_caption_gate_add(e: el)`
- `s4d_caption_gate_setup(period: time, strength: int)`
- `s4d_caption_gate_step(dt: time)`

- Chu kỳ (ms): mặc định 7600; 2600…14000.
- Biên độ (px): mặc định 6; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_caption_gate_add, s4d_caption_gate_setup, s4d_caption_gate_step } from "typo/s4d-caption-gate";
function init() {
  s4d_caption_gate_add(#l0);
  s4d_caption_gate_add(#l1);
  s4d_caption_gate_add(#l2);
  s4d_caption_gate_add(#l3);
  s4d_caption_gate_add(#l4);
  s4d_caption_gate_add(#l5);
  s4d_caption_gate_add(#l6);
  s4d_caption_gate_add(#l7);
  s4d_caption_gate_setup(7600ms, 6);
}
function update(dt: time) { s4d_caption_gate_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-caption-gate.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
