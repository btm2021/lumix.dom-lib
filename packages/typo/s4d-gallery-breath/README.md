# typo/s4d-gallery-breath 0.1.0

Chữ cả dòng thở nhẹ theo pha trễ giữa các ký tự và giữ nguyên hình dáng. Nên dùng như tiêu đề nền yên tĩnh.

## API

- `s4d_gallery_breath_add(e: el)`
- `s4d_gallery_breath_setup(period: time, strength: int)`
- `s4d_gallery_breath_step(dt: time)`

- Chu kỳ (ms): mặc định 9600; 2600…14000.
- Biên độ (px): mặc định 5; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_gallery_breath_add, s4d_gallery_breath_setup, s4d_gallery_breath_step } from "typo/s4d-gallery-breath";
function init() {
  s4d_gallery_breath_add(#l0);
  s4d_gallery_breath_add(#l1);
  s4d_gallery_breath_add(#l2);
  s4d_gallery_breath_add(#l3);
  s4d_gallery_breath_add(#l4);
  s4d_gallery_breath_add(#l5);
  s4d_gallery_breath_add(#l6);
  s4d_gallery_breath_setup(9600ms, 5);
}
function update(dt: time) { s4d_gallery_breath_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-gallery-breath.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
