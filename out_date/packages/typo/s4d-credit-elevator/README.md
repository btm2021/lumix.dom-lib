# typo/s4d-credit-elevator 0.1.0

Chữ credit dịch theo nấc như thang tầng; mỗi cặp có pha riêng để giữ dịu mắt, không mô phỏng màn hình cuộn nhanh.

## API

- `s4d_credit_elevator_add(e: el)`
- `s4d_credit_elevator_setup(period: time, strength: int)`
- `s4d_credit_elevator_step(dt: time)`

- Chu kỳ (ms): mặc định 7400; 2600…14000.
- Biên độ (px): mặc định 8; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_credit_elevator_add, s4d_credit_elevator_setup, s4d_credit_elevator_step } from "typo/s4d-credit-elevator";
function init() {
  s4d_credit_elevator_add(#l0);
  s4d_credit_elevator_add(#l1);
  s4d_credit_elevator_add(#l2);
  s4d_credit_elevator_add(#l3);
  s4d_credit_elevator_add(#l4);
  s4d_credit_elevator_add(#l5);
  s4d_credit_elevator_add(#l6);
  s4d_credit_elevator_setup(7400ms, 8);
}
function update(dt: time) { s4d_credit_elevator_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-credit-elevator.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
