# typo/s3d-datum-pair 0.1.0

Hai nửa chữ nổi lên và trượt ngược phía nhau, chạm đường chuẩn rồi tách lại. Cần chừa thêm lề hai bên ký tự.

## API

- `s3d_datum_pair_add(e: el)`
- `s3d_datum_pair_setup(period: time, strength: int)`
- `s3d_datum_pair_step(dt: time)`

- Chu kỳ (ms): mặc định 7400; 2600…14000.
- Biên độ (px): mặc định 7; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s3d_datum_pair_add, s3d_datum_pair_setup, s3d_datum_pair_step } from "typo/s3d-datum-pair";
function init() {
  s3d_datum_pair_add(#l0);
  s3d_datum_pair_add(#l1);
  s3d_datum_pair_add(#l2);
  s3d_datum_pair_add(#l3);
  s3d_datum_pair_add(#l4);
  s3d_datum_pair_setup(7400ms, 7);
}
function update(dt: time) { s3d_datum_pair_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s3d-datum-pair.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.
