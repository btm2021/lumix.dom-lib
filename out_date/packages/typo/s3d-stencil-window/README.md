# typo/s3d-stencil-window 0.1.0

Một cửa đọc sáng chạy qua dòng chữ tĩnh. Không dời ký tự nên dùng được trên bảng chỉ đủ chiều ngang cho một dòng.

## API

- `s3d_stencil_window_add(e: el)`
- `s3d_stencil_window_setup(period: time, strength: int)`
- `s3d_stencil_window_step(dt: time)`

- Chu kỳ (ms): mặc định 6200; 2600…14000.
- Biên độ (px): mặc định 5; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s3d_stencil_window_add, s3d_stencil_window_setup, s3d_stencil_window_step } from "typo/s3d-stencil-window";
function init() {
  s3d_stencil_window_add(#l0);
  s3d_stencil_window_add(#l1);
  s3d_stencil_window_add(#l2);
  s3d_stencil_window_add(#l3);
  s3d_stencil_window_add(#l4);
  s3d_stencil_window_add(#l5);
  s3d_stencil_window_setup(6200ms, 5);
}
function update(dt: time) { s3d_stencil_window_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s3d-stencil-window.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
