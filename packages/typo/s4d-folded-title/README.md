# typo/s4d-folded-title 0.1.0

Khoảng cách giữa chữ co nhẹ rồi giãn trở lại, biên độ cao nhất ở giữa dòng. Mép trái phải có độ dịch giảm dần.

## API

- `s4d_folded_title_add(e: el)`
- `s4d_folded_title_setup(period: time, strength: int)`
- `s4d_folded_title_step(dt: time)`

- Chu kỳ (ms): mặc định 7900; 2600…14000.
- Biên độ (px): mặc định 6; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_folded_title_add, s4d_folded_title_setup, s4d_folded_title_step } from "typo/s4d-folded-title";
function init() {
  s4d_folded_title_add(#l0);
  s4d_folded_title_add(#l1);
  s4d_folded_title_add(#l2);
  s4d_folded_title_add(#l3);
  s4d_folded_title_add(#l4);
  s4d_folded_title_add(#l5);
  s4d_folded_title_add(#l6);
  s4d_folded_title_setup(7900ms, 6);
}
function update(dt: time) { s4d_folded_title_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-folded-title.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
