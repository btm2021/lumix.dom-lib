# typo/s4d-three-line-index 0.1.0

Dòng mã hồ sơ thay giữa ba cao độ nhỏ. Nhịp nấc giúp phân biệt vùng chữ mà không đổi khả năng đọc.

## API

- `s4d_three_line_index_add(e: el)`
- `s4d_three_line_index_setup(period: time, strength: int)`
- `s4d_three_line_index_step(dt: time)`

- Chu kỳ (ms): mặc định 6000; 2600…14000.
- Biên độ (px): mặc định 6; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_three_line_index_add, s4d_three_line_index_setup, s4d_three_line_index_step } from "typo/s4d-three-line-index";
function init() {
  s4d_three_line_index_add(#l0);
  s4d_three_line_index_add(#l1);
  s4d_three_line_index_add(#l2);
  s4d_three_line_index_add(#l3);
  s4d_three_line_index_add(#l4);
  s4d_three_line_index_add(#l5);
  s4d_three_line_index_add(#l6);
  s4d_three_line_index_setup(6000ms, 6);
}
function update(dt: time) { s4d_three_line_index_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-three-line-index.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
