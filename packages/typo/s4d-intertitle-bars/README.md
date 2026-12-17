# typo/s4d-intertitle-bars 0.1.0

Các ký tự chẵn và lẻ có thanh nền ảo khác pha, cho chuyển động như intertitle phim câm ở độ phân giải thấp.

## API

- `s4d_intertitle_bars_add(e: el)`
- `s4d_intertitle_bars_setup(period: time, strength: int)`
- `s4d_intertitle_bars_step(dt: time)`

- Chu kỳ (ms): mặc định 8100; 2600…14000.
- Biên độ (px): mặc định 6; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_intertitle_bars_add, s4d_intertitle_bars_setup, s4d_intertitle_bars_step } from "typo/s4d-intertitle-bars";
function init() {
  s4d_intertitle_bars_add(#l0);
  s4d_intertitle_bars_add(#l1);
  s4d_intertitle_bars_add(#l2);
  s4d_intertitle_bars_add(#l3);
  s4d_intertitle_bars_add(#l4);
  s4d_intertitle_bars_add(#l5);
  s4d_intertitle_bars_add(#l6);
  s4d_intertitle_bars_add(#l7);
  s4d_intertitle_bars_add(#l8);
  s4d_intertitle_bars_add(#l9);
  s4d_intertitle_bars_setup(8100ms, 6);
}
function update(dt: time) { s4d_intertitle_bars_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-intertitle-bars.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
