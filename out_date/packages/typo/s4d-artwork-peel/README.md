# typo/s4d-artwork-peel 0.1.0

Các ký tự nhấc lên rồi dịch chéo nhẹ theo thứ tự đọc. Thiết kế bổ sung ảnh minh họa giả lập chuyển lớp mà không đòi asset.

## API

- `s4d_artwork_peel_add(e: el)`
- `s4d_artwork_peel_setup(period: time, strength: int)`
- `s4d_artwork_peel_step(dt: time)`

- Chu kỳ (ms): mặc định 8200; 2600…14000.
- Biên độ (px): mặc định 7; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_artwork_peel_add, s4d_artwork_peel_setup, s4d_artwork_peel_step } from "typo/s4d-artwork-peel";
function init() {
  s4d_artwork_peel_add(#l0);
  s4d_artwork_peel_add(#l1);
  s4d_artwork_peel_add(#l2);
  s4d_artwork_peel_add(#l3);
  s4d_artwork_peel_add(#l4);
  s4d_artwork_peel_add(#l5);
  s4d_artwork_peel_add(#l6);
  s4d_artwork_peel_setup(8200ms, 7);
}
function update(dt: time) { s4d_artwork_peel_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-artwork-peel.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
