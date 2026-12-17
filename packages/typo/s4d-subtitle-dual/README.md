# typo/s4d-subtitle-dual 0.1.0

Hai nửa dòng phụ đề tách theo đường cong có nhịp nghỉ, di chuyển khác trục để người xem đọc vẫn liền mạch.

## API

- `s4d_subtitle_dual_add(e: el)`
- `s4d_subtitle_dual_setup(period: time, strength: int)`
- `s4d_subtitle_dual_step(dt: time)`

- Chu kỳ (ms): mặc định 7800; 2600…14000.
- Biên độ (px): mặc định 6; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_subtitle_dual_add, s4d_subtitle_dual_setup, s4d_subtitle_dual_step } from "typo/s4d-subtitle-dual";
function init() {
  s4d_subtitle_dual_add(#l0);
  s4d_subtitle_dual_add(#l1);
  s4d_subtitle_dual_add(#l2);
  s4d_subtitle_dual_add(#l3);
  s4d_subtitle_dual_add(#l4);
  s4d_subtitle_dual_setup(7800ms, 6);
}
function update(dt: time) { s4d_subtitle_dual_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-subtitle-dual.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
