# typo/s4d-programme-shuffle 0.1.0

Các nhóm chữ lịch chiếu sắp lại vị trí theo nhịp nhóm. Chỉ các ký tự cùng nhóm thay đổi cùng lúc để dễ đọc.

## API

- `s4d_programme_shuffle_add(e: el)`
- `s4d_programme_shuffle_setup(period: time, strength: int)`
- `s4d_programme_shuffle_step(dt: time)`

- Chu kỳ (ms): mặc định 7200; 2600…14000.
- Biên độ (px): mặc định 7; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_programme_shuffle_add, s4d_programme_shuffle_setup, s4d_programme_shuffle_step } from "typo/s4d-programme-shuffle";
function init() {
  s4d_programme_shuffle_add(#l0);
  s4d_programme_shuffle_add(#l1);
  s4d_programme_shuffle_add(#l2);
  s4d_programme_shuffle_add(#l3);
  s4d_programme_shuffle_add(#l4);
  s4d_programme_shuffle_add(#l5);
  s4d_programme_shuffle_setup(7200ms, 7);
}
function update(dt: time) { s4d_programme_shuffle_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-programme-shuffle.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
