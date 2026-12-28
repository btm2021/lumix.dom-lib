# typo/s4d-quiet-letterbox 0.1.0

Dòng chữ đứng yên, tải nhấn từ tâm ra biên như lời nhắc trước suất phim. Biên độ điều khiển độ rộng vùng nhấn.

## API

- `s4d_quiet_letterbox_add(e: el)`
- `s4d_quiet_letterbox_setup(period: time, strength: int)`
- `s4d_quiet_letterbox_step(dt: time)`

- Chu kỳ (ms): mặc định 9700; 2600…14000.
- Biên độ (px): mặc định 6; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_quiet_letterbox_add, s4d_quiet_letterbox_setup, s4d_quiet_letterbox_step } from "typo/s4d-quiet-letterbox";
function init() {
  s4d_quiet_letterbox_add(#l0);
  s4d_quiet_letterbox_add(#l1);
  s4d_quiet_letterbox_add(#l2);
  s4d_quiet_letterbox_add(#l3);
  s4d_quiet_letterbox_add(#l4);
  s4d_quiet_letterbox_add(#l5);
  s4d_quiet_letterbox_setup(9700ms, 6);
}
function update(dt: time) { s4d_quiet_letterbox_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-quiet-letterbox.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
